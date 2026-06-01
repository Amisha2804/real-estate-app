import { Role, VisitStatus } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { buildMeta, getPagination } from '../../utils/pagination';
import { createNotification } from '../../services/notification.service';

const visitInclude = {
  property: {
    select: {
      id: true,
      slug: true,
      title: true,
      city: true,
      images: { take: 1, orderBy: { isPrimary: 'desc' as const }, select: { url: true } },
    },
  },
  user: { select: { id: true, fullName: true, phone: true, avatarUrl: true } },
  agent: { select: { id: true, fullName: true, phone: true, avatarUrl: true } },
};

export async function scheduleVisit(input: {
  userId: string;
  propertyId: string;
  scheduledAt: Date;
  note?: string;
}) {
  const property = await prisma.property.findUnique({
    where: { id: input.propertyId },
    select: { id: true, agentId: true, title: true },
  });
  if (!property) throw ApiError.notFound('Property not found');
  if (property.agentId === input.userId) {
    throw ApiError.badRequest('You cannot book a visit for your own listing');
  }

  const visit = await prisma.visit.create({
    data: {
      propertyId: input.propertyId,
      userId: input.userId,
      agentId: property.agentId,
      scheduledAt: input.scheduledAt,
      note: input.note,
      status: VisitStatus.REQUESTED,
    },
    include: visitInclude,
  });

  await createNotification({
    userId: property.agentId,
    type: 'VISIT_REQUEST',
    title: 'New visit request',
    body: `A buyer requested a visit for "${property.title}".`,
    data: { visitId: visit.id, propertyId: property.id },
    push: true,
  }).catch(() => undefined);

  return visit;
}

export async function listForUser(
  userId: string,
  role: Role,
  query: { page?: unknown; limit?: unknown; as?: string },
) {
  const { page, limit, skip } = getPagination(query);
  // Agents default to viewing visits to their listings; users view their bookings.
  const asAgent = role !== Role.USER && query.as !== 'user';
  const where = asAgent ? { agentId: userId } : { userId };

  const [items, total] = await Promise.all([
    prisma.visit.findMany({
      where,
      orderBy: { scheduledAt: 'desc' },
      skip,
      take: limit,
      include: visitInclude,
    }),
    prisma.visit.count({ where }),
  ]);
  return { items, meta: buildMeta(total, page, limit) };
}

export async function updateVisit(
  visitId: string,
  user: { id: string; role: Role },
  input: { status?: VisitStatus; scheduledAt?: Date; note?: string },
) {
  const visit = await prisma.visit.findUnique({ where: { id: visitId } });
  if (!visit) throw ApiError.notFound('Visit not found');

  const isParticipant =
    visit.userId === user.id || visit.agentId === user.id || user.role === Role.ADMIN;
  if (!isParticipant) throw ApiError.forbidden('Not allowed to modify this visit');

  // A buyer may only cancel/reschedule; agents can confirm/complete/cancel.
  const buyerIsActing = visit.userId === user.id && user.role === Role.USER;
  if (buyerIsActing && input.status && input.status !== VisitStatus.CANCELLED) {
    throw ApiError.forbidden('Buyers can only cancel a visit');
  }

  const updated = await prisma.visit.update({
    where: { id: visitId },
    data: {
      ...(input.status ? { status: input.status } : {}),
      ...(input.scheduledAt
        ? { scheduledAt: input.scheduledAt, status: VisitStatus.RESCHEDULED }
        : {}),
      ...(input.note !== undefined ? { note: input.note } : {}),
    },
    include: visitInclude,
  });

  // Notify the other participant of the change.
  const notifyUserId = user.id === updated.agentId ? updated.userId : updated.agentId;
  await createNotification({
    userId: notifyUserId,
    type: 'VISIT_UPDATE',
    title: 'Visit updated',
    body: `Visit for "${updated.property.title}" is now ${updated.status}.`,
    data: { visitId: updated.id },
    push: true,
  }).catch(() => undefined);

  return updated;
}
