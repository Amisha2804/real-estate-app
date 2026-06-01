import { LeadStatus, PropertyStatus, SubscriptionStatus } from '@prisma/client';
import { prisma } from '../../config/prisma';

/** Aggregate dashboard analytics for a single agent. */
export async function getAnalytics(agentId: string) {
  const [
    statusGroups,
    viewsAgg,
    favoritesCount,
    leadsTotal,
    leadGroups,
    visitsCount,
    activeSub,
    topProperties,
    recentLeads,
  ] = await Promise.all([
    prisma.property.groupBy({
      by: ['status'],
      where: { agentId },
      _count: { _all: true },
    }),
    prisma.property.aggregate({ where: { agentId }, _sum: { viewsCount: true } }),
    prisma.favorite.count({ where: { property: { agentId } } }),
    prisma.lead.count({ where: { agentId } }),
    prisma.lead.groupBy({ by: ['status'], where: { agentId }, _count: { _all: true } }),
    prisma.visit.count({ where: { agentId } }),
    prisma.subscription.findFirst({
      where: { agentId, status: SubscriptionStatus.ACTIVE, expiresAt: { gt: new Date() } },
      include: { plan: true },
      orderBy: { expiresAt: 'desc' },
    }),
    prisma.property.findMany({
      where: { agentId },
      orderBy: { viewsCount: 'desc' },
      take: 5,
      select: {
        id: true,
        slug: true,
        title: true,
        viewsCount: true,
        status: true,
        _count: { select: { favorites: true, leads: true } },
      },
    }),
    prisma.lead.findMany({
      where: { agentId },
      orderBy: { createdAt: 'desc' },
      take: 5,
      include: { property: { select: { id: true, title: true } } },
    }),
  ]);

  const byStatus = Object.fromEntries(
    statusGroups.map((g) => [g.status, g._count._all]),
  ) as Record<PropertyStatus, number>;
  const leadsByStatus = Object.fromEntries(
    leadGroups.map((g) => [g.status, g._count._all]),
  ) as Record<LeadStatus, number>;

  const totalListings = statusGroups.reduce((sum, g) => sum + g._count._all, 0);

  return {
    listings: {
      total: totalListings,
      active: byStatus[PropertyStatus.APPROVED] ?? 0,
      pending: byStatus[PropertyStatus.PENDING] ?? 0,
      rejected: byStatus[PropertyStatus.REJECTED] ?? 0,
      sold: byStatus[PropertyStatus.SOLD] ?? 0,
      byStatus,
    },
    engagement: {
      totalViews: viewsAgg._sum.viewsCount ?? 0,
      totalFavorites: favoritesCount,
      totalVisits: visitsCount,
    },
    leads: {
      total: leadsTotal,
      new: leadsByStatus[LeadStatus.NEW] ?? 0,
      converted: leadsByStatus[LeadStatus.CONVERTED] ?? 0,
      byStatus: leadsByStatus,
    },
    subscription: activeSub
      ? {
          plan: activeSub.plan.name,
          status: activeSub.status,
          expiresAt: activeSub.expiresAt,
          listingLimit: activeSub.plan.listingLimit,
        }
      : null,
    topProperties,
    recentLeads,
  };
}
