import { LeadStatus, Prisma } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { buildMeta, getPagination } from '../../utils/pagination';
import { createNotification } from '../../services/notification.service';

export async function createLead(input: {
  propertyId?: string;
  agentId?: string;
  userId?: string;
  name: string;
  phone: string;
  email?: string;
  message?: string;
  source?: string;
}) {
  let agentId = input.agentId;
  let propertyTitle: string | undefined;

  if (input.propertyId) {
    const property = await prisma.property.findUnique({
      where: { id: input.propertyId },
      select: { agentId: true, title: true },
    });
    if (!property) throw ApiError.notFound('Property not found');
    agentId = property.agentId;
    propertyTitle = property.title;
  }

  if (!agentId) throw ApiError.badRequest('Unable to resolve the agent for this lead');

  const lead = await prisma.lead.create({
    data: {
      propertyId: input.propertyId,
      agentId,
      userId: input.userId,
      name: input.name,
      phone: input.phone,
      email: input.email,
      message: input.message,
      source: input.source ?? 'app',
      status: LeadStatus.NEW,
    },
  });

  await createNotification({
    userId: agentId,
    type: 'NEW_LEAD',
    title: 'New lead 🚀',
    body: propertyTitle
      ? `${input.name} is interested in "${propertyTitle}".`
      : `${input.name} wants to connect with you.`,
    data: { leadId: lead.id },
    push: true,
  }).catch(() => undefined);

  return lead;
}

export async function listAgentLeads(
  agentId: string,
  query: { status?: LeadStatus; page?: unknown; limit?: unknown },
) {
  const { page, limit, skip } = getPagination(query);
  const where: Prisma.LeadWhereInput = { agentId };
  if (query.status) where.status = query.status;

  const [items, total] = await Promise.all([
    prisma.lead.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      include: {
        property: { select: { id: true, slug: true, title: true } },
      },
    }),
    prisma.lead.count({ where }),
  ]);
  return { items, meta: buildMeta(total, page, limit) };
}

export async function updateLeadStatus(leadId: string, agentId: string, status: LeadStatus) {
  const lead = await prisma.lead.findUnique({ where: { id: leadId }, select: { agentId: true } });
  if (!lead) throw ApiError.notFound('Lead not found');
  if (lead.agentId !== agentId) throw ApiError.forbidden('Not your lead');

  return prisma.lead.update({ where: { id: leadId }, data: { status } });
}
