import {
  LeadStatus,
  NotificationType,
  Prisma,
  PropertyStatus,
  Role,
  SubscriptionStatus,
} from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { buildMeta, getPagination } from '../../utils/pagination';
import { publicUserSelect } from '../user/user.select';
import { propertyCardSelect } from '../property/property.select';
import { broadcastNotification } from '../../services/notification.service';

// ───────────────── Dashboard ─────────────────

export async function getDashboard() {
  const since30 = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000);

  const [
    totalUsers,
    totalAgents,
    verifiedAgents,
    propertyStatus,
    pendingApprovals,
    totalLeads,
    totalVisits,
    activeSubs,
    newUsers30,
    newProps30,
    recentUsers,
    recentProperties,
  ] = await Promise.all([
    prisma.user.count({ where: { role: Role.USER } }),
    prisma.user.count({ where: { role: Role.AGENT } }),
    prisma.agentProfile.count({ where: { isVerified: true } }),
    prisma.property.groupBy({ by: ['status'], _count: { _all: true } }),
    prisma.property.count({ where: { status: PropertyStatus.PENDING } }),
    prisma.lead.count(),
    prisma.visit.count(),
    prisma.subscription.count({
      where: { status: SubscriptionStatus.ACTIVE, expiresAt: { gt: new Date() } },
    }),
    prisma.user.count({ where: { createdAt: { gte: since30 } } }),
    prisma.property.count({ where: { createdAt: { gte: since30 } } }),
    prisma.user.findMany({ orderBy: { createdAt: 'desc' }, take: 6, select: publicUserSelect }),
    prisma.property.findMany({
      orderBy: { createdAt: 'desc' },
      take: 6,
      select: { ...propertyCardSelect, agent: { select: { id: true, fullName: true } } },
    }),
  ]);

  const byStatus = Object.fromEntries(
    propertyStatus.map((g) => [g.status, g._count._all]),
  ) as Record<PropertyStatus, number>;

  return {
    totals: {
      users: totalUsers,
      agents: totalAgents,
      verifiedAgents,
      properties: propertyStatus.reduce((s, g) => s + g._count._all, 0),
      pendingApprovals,
      leads: totalLeads,
      visits: totalVisits,
      activeSubscriptions: activeSubs,
    },
    propertiesByStatus: byStatus,
    last30Days: { newUsers: newUsers30, newProperties: newProps30 },
    recentUsers,
    recentProperties,
  };
}

// ───────────────── User management ─────────────────

export async function listUsers(query: {
  role?: Role;
  q?: string;
  isActive?: 'true' | 'false';
  page?: unknown;
  limit?: unknown;
}) {
  const { page, limit, skip } = getPagination(query);
  const where: Prisma.UserWhereInput = {};
  if (query.role) where.role = query.role;
  if (query.isActive) where.isActive = query.isActive === 'true';
  if (query.q) {
    where.OR = [
      { fullName: { contains: query.q, mode: 'insensitive' } },
      { email: { contains: query.q, mode: 'insensitive' } },
      { phone: { contains: query.q } },
    ];
  }

  const [items, total] = await Promise.all([
    prisma.user.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      select: { ...publicUserSelect, _count: { select: { properties: true } } },
    }),
    prisma.user.count({ where }),
  ]);
  return { items, meta: buildMeta(total, page, limit) };
}

export async function getUser(id: string) {
  const user = await prisma.user.findUnique({
    where: { id },
    select: {
      ...publicUserSelect,
      agentProfile: true,
      _count: { select: { properties: true, leadsAsAgent: true } },
    },
  });
  if (!user) throw ApiError.notFound('User not found');
  return user;
}

export async function updateUser(id: string, input: { isActive?: boolean; role?: Role }) {
  if (!(await prisma.user.findUnique({ where: { id }, select: { id: true } }))) {
    throw ApiError.notFound('User not found');
  }
  return prisma.user.update({
    where: { id },
    data: input,
    select: publicUserSelect,
  });
}

// ───────────────── Agent verification ─────────────────

export async function listAgents(query: { verified?: boolean; page?: unknown; limit?: unknown }) {
  const { page, limit, skip } = getPagination(query);
  const where: Prisma.UserWhereInput = { role: Role.AGENT };
  if (query.verified !== undefined) {
    where.agentProfile = { isVerified: query.verified };
  }
  const [items, total] = await Promise.all([
    prisma.user.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      select: {
        ...publicUserSelect,
        agentProfile: true,
        _count: { select: { properties: true } },
      },
    }),
    prisma.user.count({ where }),
  ]);
  return { items, meta: buildMeta(total, page, limit) };
}

export async function verifyAgent(agentUserId: string, adminId: string, isVerified: boolean) {
  const user = await prisma.user.findUnique({
    where: { id: agentUserId },
    select: { id: true, role: true },
  });
  if (!user || user.role !== Role.AGENT) throw ApiError.notFound('Agent not found');

  const data = {
    isVerified,
    verifiedAt: isVerified ? new Date() : null,
    verifiedById: isVerified ? adminId : null,
  };
  return prisma.agentProfile.upsert({
    where: { userId: agentUserId },
    create: { userId: agentUserId, ...data },
    update: data,
  });
}

// ───────────────── Property moderation ─────────────────

export async function listProperties(query: {
  status?: PropertyStatus;
  q?: string;
  page?: unknown;
  limit?: unknown;
}) {
  const { page, limit, skip } = getPagination(query);
  const where: Prisma.PropertyWhereInput = {};
  if (query.status) where.status = query.status;
  if (query.q) {
    where.OR = [
      { title: { contains: query.q, mode: 'insensitive' } },
      { city: { contains: query.q, mode: 'insensitive' } },
    ];
  }
  const [items, total] = await Promise.all([
    prisma.property.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      select: { ...propertyCardSelect, agent: { select: { id: true, fullName: true, phone: true } } },
    }),
    prisma.property.count({ where }),
  ]);
  return { items, meta: buildMeta(total, page, limit) };
}

// ───────────────── Reports ─────────────────

export async function getReports() {
  const [topCities, topAgents, leadConversion, listingsByType] = await Promise.all([
    prisma.property.groupBy({
      by: ['city'],
      where: { status: PropertyStatus.APPROVED },
      _count: { _all: true },
      orderBy: { _count: { city: 'desc' } },
      take: 10,
    }),
    prisma.property.groupBy({
      by: ['agentId'],
      _count: { _all: true },
      _sum: { viewsCount: true },
      orderBy: { _count: { agentId: 'desc' } },
      take: 10,
    }),
    prisma.lead.groupBy({ by: ['status'], _count: { _all: true } }),
    prisma.property.groupBy({ by: ['propertyType'], _count: { _all: true } }),
  ]);

  // Hydrate top agents with their names.
  const agentIds = topAgents.map((a) => a.agentId);
  const agents = await prisma.user.findMany({
    where: { id: { in: agentIds } },
    select: { id: true, fullName: true },
  });
  const nameById = new Map(agents.map((a) => [a.id, a.fullName]));

  const converted =
    leadConversion.find((l) => l.status === LeadStatus.CONVERTED)?._count._all ?? 0;
  const totalLeads = leadConversion.reduce((s, l) => s + l._count._all, 0);

  return {
    topCities: topCities.map((c) => ({ city: c.city, listings: c._count._all })),
    topAgents: topAgents.map((a) => ({
      agentId: a.agentId,
      name: nameById.get(a.agentId) ?? 'Unknown',
      listings: a._count._all,
      totalViews: a._sum.viewsCount ?? 0,
    })),
    leadsByStatus: leadConversion.map((l) => ({ status: l.status, count: l._count._all })),
    conversionRate: totalLeads ? Math.round((converted / totalLeads) * 1000) / 10 : 0,
    listingsByType: listingsByType.map((l) => ({ type: l.propertyType, count: l._count._all })),
  };
}

// ───────────────── Push control ─────────────────

export async function broadcast(input: {
  title: string;
  body: string;
  type?: NotificationType;
  role?: Role;
  userIds?: string[];
}) {
  let userIds = input.userIds;
  if (!userIds || userIds.length === 0) {
    const users = await prisma.user.findMany({
      where: { isActive: true, ...(input.role ? { role: input.role } : {}) },
      select: { id: true },
    });
    userIds = users.map((u) => u.id);
  }
  await broadcastNotification(
    userIds,
    input.type ?? NotificationType.PROMOTION,
    input.title,
    input.body,
  );
  return { sentTo: userIds.length };
}
