import { SubscriptionInterval, SubscriptionStatus } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { slugify } from '../../utils/slug';
import { createNotification } from '../../services/notification.service';

export async function listPlans(opts: { includeInactive?: boolean } = {}) {
  return prisma.subscriptionPlan.findMany({
    where: opts.includeInactive ? {} : { isActive: true },
    orderBy: [{ sortOrder: 'asc' }, { priceCents: 'asc' }],
  });
}

export async function createPlan(input: {
  name: string;
  priceCents: number;
  currency?: string;
  interval?: SubscriptionInterval;
  listingLimit?: number;
  features?: string[];
  isActive?: boolean;
  sortOrder?: number;
}) {
  let slug = slugify(input.name);
  if (await prisma.subscriptionPlan.findUnique({ where: { slug } })) {
    slug = `${slug}-${Date.now().toString(36)}`;
  }
  return prisma.subscriptionPlan.create({
    data: { ...input, slug, features: input.features ?? [] },
  });
}

export async function updatePlan(id: string, input: Record<string, unknown>) {
  if (!(await prisma.subscriptionPlan.findUnique({ where: { id } }))) {
    throw ApiError.notFound('Plan not found');
  }
  return prisma.subscriptionPlan.update({ where: { id }, data: input });
}

export async function deletePlan(id: string) {
  await prisma.subscriptionPlan.update({ where: { id }, data: { isActive: false } });
  return { archived: true };
}

function computeExpiry(interval: SubscriptionInterval): Date {
  const now = new Date();
  if (interval === SubscriptionInterval.YEAR) {
    now.setFullYear(now.getFullYear() + 1);
  } else {
    now.setMonth(now.getMonth() + 1);
  }
  return now;
}

/**
 * Subscribe an agent to a plan. NOTE: payment integration is out of scope —
 * this assumes payment succeeded and activates the subscription immediately.
 */
export async function subscribe(agentId: string, planId: string, autoRenew = false) {
  const plan = await prisma.subscriptionPlan.findFirst({
    where: { id: planId, isActive: true },
  });
  if (!plan) throw ApiError.notFound('Plan not found or inactive');

  const subscription = await prisma.$transaction(async (tx) => {
    // Expire any currently-active subscription.
    await tx.subscription.updateMany({
      where: { agentId, status: SubscriptionStatus.ACTIVE },
      data: { status: SubscriptionStatus.EXPIRED },
    });
    return tx.subscription.create({
      data: {
        agentId,
        planId,
        status: SubscriptionStatus.ACTIVE,
        expiresAt: computeExpiry(plan.interval),
        autoRenew,
      },
      include: { plan: true },
    });
  });

  await createNotification({
    userId: agentId,
    type: 'SUBSCRIPTION',
    title: 'Subscription activated',
    body: `Your "${plan.name}" plan is now active.`,
    push: true,
  }).catch(() => undefined);

  return subscription;
}

export async function getMySubscription(agentId: string) {
  return prisma.subscription.findFirst({
    where: { agentId },
    orderBy: { createdAt: 'desc' },
    include: { plan: true },
  });
}

export async function cancel(agentId: string, subscriptionId: string) {
  const sub = await prisma.subscription.findUnique({ where: { id: subscriptionId } });
  if (!sub || sub.agentId !== agentId) throw ApiError.notFound('Subscription not found');
  return prisma.subscription.update({
    where: { id: subscriptionId },
    data: { status: SubscriptionStatus.CANCELLED, autoRenew: false },
  });
}
