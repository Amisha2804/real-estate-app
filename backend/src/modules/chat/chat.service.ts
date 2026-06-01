import { Role } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { buildMeta, getPagination } from '../../utils/pagination';
import { createNotification } from '../../services/notification.service';

const participantSelect = { id: true, fullName: true, avatarUrl: true, role: true };

/** Resolve which of the two users is the agent (conversations are buyer↔agent). */
async function resolveRoles(currentUserId: string, targetUserId: string, propertyId?: string) {
  if (currentUserId === targetUserId) {
    throw ApiError.badRequest('You cannot start a conversation with yourself');
  }

  if (propertyId) {
    const property = await prisma.property.findUnique({
      where: { id: propertyId },
      select: { agentId: true },
    });
    if (!property) throw ApiError.notFound('Property not found');
    const agentId = property.agentId;
    const buyerId = agentId === currentUserId ? targetUserId : currentUserId;
    if (![currentUserId, targetUserId].includes(agentId) && currentUserId !== buyerId) {
      // current user must be a participant
    }
    return { agentId, buyerId };
  }

  const users = await prisma.user.findMany({
    where: { id: { in: [currentUserId, targetUserId] } },
    select: { id: true, role: true },
  });
  const agent = users.find((u) => u.role === Role.AGENT);
  const agentId = agent?.id ?? targetUserId; // fall back: treat target as agent
  const buyerId = agentId === currentUserId ? targetUserId : currentUserId;
  return { agentId, buyerId };
}

export async function getOrCreateConversation(
  currentUserId: string,
  targetUserId: string,
  propertyId?: string,
) {
  const { agentId, buyerId } = await resolveRoles(currentUserId, targetUserId, propertyId);

  const existing = await prisma.conversation.findFirst({
    where: { agentId, buyerId, propertyId: propertyId ?? null },
  });
  if (existing) return existing;

  return prisma.conversation.create({
    data: { agentId, buyerId, propertyId: propertyId ?? null },
  });
}

async function assertParticipant(conversationId: string, userId: string) {
  const convo = await prisma.conversation.findUnique({ where: { id: conversationId } });
  if (!convo) throw ApiError.notFound('Conversation not found');
  if (convo.buyerId !== userId && convo.agentId !== userId) {
    throw ApiError.forbidden('You are not part of this conversation');
  }
  return convo;
}

export async function listConversations(userId: string, query: { page?: unknown; limit?: unknown }) {
  const { page, limit, skip } = getPagination(query);
  const where = { OR: [{ buyerId: userId }, { agentId: userId }] };

  const [rows, total] = await Promise.all([
    prisma.conversation.findMany({
      where,
      orderBy: { lastMessageAt: 'desc' },
      skip,
      take: limit,
      include: {
        buyer: { select: participantSelect },
        agent: { select: participantSelect },
        property: { select: { id: true, slug: true, title: true } },
        _count: {
          select: { messages: { where: { isRead: false, NOT: { senderId: userId } } } },
        },
      },
    }),
    prisma.conversation.count({ where }),
  ]);

  // Reshape: expose the *other* participant + unread count.
  const items = rows.map((c) => {
    const other = c.buyerId === userId ? c.agent : c.buyer;
    return {
      id: c.id,
      property: c.property,
      lastMessage: c.lastMessage,
      lastMessageAt: c.lastMessageAt,
      unreadCount: c._count.messages,
      participant: other,
    };
  });

  return { items, meta: buildMeta(total, page, limit) };
}

export async function getMessages(
  conversationId: string,
  userId: string,
  query: { page?: unknown; limit?: unknown },
) {
  await assertParticipant(conversationId, userId);
  const { page, limit, skip } = getPagination(query);

  const [items, total] = await Promise.all([
    prisma.message.findMany({
      where: { conversationId },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      include: { sender: { select: participantSelect } },
    }),
    prisma.message.count({ where: { conversationId } }),
  ]);

  return { items: items.reverse(), meta: buildMeta(total, page, limit) };
}

export async function sendMessage(
  conversationId: string,
  senderId: string,
  content: string,
  attachmentUrl?: string,
) {
  const convo = await assertParticipant(conversationId, senderId);

  const [message] = await prisma.$transaction([
    prisma.message.create({
      data: { conversationId, senderId, content, attachmentUrl },
      include: { sender: { select: participantSelect } },
    }),
    prisma.conversation.update({
      where: { id: conversationId },
      data: { lastMessage: content.slice(0, 140), lastMessageAt: new Date() },
    }),
  ]);

  const recipientId = convo.buyerId === senderId ? convo.agentId : convo.buyerId;
  await createNotification({
    userId: recipientId,
    type: 'NEW_MESSAGE',
    title: message.sender.fullName,
    body: content.slice(0, 120),
    data: { conversationId },
    push: true,
  }).catch(() => undefined);

  return { message, recipientId };
}

export async function markRead(conversationId: string, userId: string) {
  await assertParticipant(conversationId, userId);
  await prisma.message.updateMany({
    where: { conversationId, isRead: false, NOT: { senderId: userId } },
    data: { isRead: true },
  });
  return { read: true };
}
