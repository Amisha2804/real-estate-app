import { Prisma, SavingsFrequency, SavingsGoalStatus, SavingsTxnType } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { createNotification } from '../../services/notification.service';

type GoalWithProperty = Prisma.SavingsGoalGetPayload<{
  include: { property: { select: { id: true; slug: true; title: true; price: true } } };
}>;

const propertySelect = {
  property: { select: { id: true, slug: true, title: true, price: true } },
} satisfies Prisma.SavingsGoalInclude;

const DAY_MS = 24 * 60 * 60 * 1000;

/** Add computed progress + projection fields and convert Decimals to numbers. */
function decorate(goal: GoalWithProperty) {
  const target = Number(goal.targetAmount);
  const saved = Number(goal.savedAmount);
  const remaining = Math.max(0, target - saved);
  const progress = target > 0 ? Math.min(1, saved / target) : 0;

  let monthsLeft: number | null = null;
  let suggestedMonthly: number | null = null;
  let projectedValue = saved;

  if (goal.targetDate) {
    const days = Math.max(0, (goal.targetDate.getTime() - Date.now()) / DAY_MS);
    monthsLeft = Math.ceil(days / 30);
    if (monthsLeft > 0) suggestedMonthly = Math.round((remaining / monthsLeft) * 100) / 100;
    // Simple-interest projection of what's already saved by the target date.
    projectedValue = Math.round(saved * (1 + (goal.interestRate / 100) * (days / 365)) * 100) / 100;
  }

  return {
    id: goal.id,
    title: goal.title,
    currency: goal.currency,
    targetAmount: target,
    savedAmount: saved,
    remaining,
    progress: Math.round(progress * 1000) / 1000,
    targetDate: goal.targetDate,
    monthsLeft,
    suggestedMonthly,
    interestRate: goal.interestRate,
    projectedValue,
    autoSaveAmount: goal.autoSaveAmount ? Number(goal.autoSaveAmount) : null,
    autoSaveFrequency: goal.autoSaveFrequency,
    roundUpEnabled: goal.roundUpEnabled,
    status: goal.status,
    property: goal.property
      ? { ...goal.property, price: Number(goal.property.price) }
      : null,
    createdAt: goal.createdAt,
  };
}

export async function listGoals(userId: string) {
  const goals = await prisma.savingsGoal.findMany({
    where: { userId },
    orderBy: { createdAt: 'desc' },
    include: propertySelect,
  });
  return goals.map(decorate);
}

export async function getGoal(userId: string, id: string) {
  const goal = await prisma.savingsGoal.findFirst({
    where: { id, userId },
    include: { ...propertySelect, transactions: { orderBy: { createdAt: 'desc' }, take: 50 } },
  });
  if (!goal) throw ApiError.notFound('Savings goal not found');
  const { transactions, ...rest } = goal;
  return {
    ...decorate(rest as GoalWithProperty),
    transactions: transactions.map((t) => ({
      id: t.id,
      amount: Number(t.amount),
      type: t.type,
      note: t.note,
      createdAt: t.createdAt,
    })),
  };
}

interface CreateInput {
  title: string;
  propertyId?: string;
  targetAmount?: number;
  targetDate?: Date;
  autoSaveAmount?: number;
  autoSaveFrequency?: SavingsFrequency;
  roundUpEnabled?: boolean;
  interestRate?: number;
}

/** Default down-payment target = 20% of the linked property price. */
const DOWN_PAYMENT_RATIO = 0.2;

export async function createGoal(userId: string, input: CreateInput) {
  let targetAmount = input.targetAmount;

  if (input.propertyId) {
    const property = await prisma.property.findUnique({
      where: { id: input.propertyId },
      select: { id: true, price: true, title: true },
    });
    if (!property) throw ApiError.notFound('Property not found');
    if (targetAmount == null) {
      targetAmount = Math.round(Number(property.price) * DOWN_PAYMENT_RATIO);
    }
  }

  if (targetAmount == null || targetAmount <= 0) {
    throw ApiError.badRequest('A positive target amount is required');
  }

  const goal = await prisma.savingsGoal.create({
    data: {
      userId,
      title: input.title,
      propertyId: input.propertyId ?? null,
      targetAmount,
      targetDate: input.targetDate,
      autoSaveAmount: input.autoSaveAmount,
      autoSaveFrequency: input.autoSaveFrequency,
      roundUpEnabled: input.roundUpEnabled ?? false,
      interestRate: input.interestRate ?? 5,
    },
    include: propertySelect,
  });
  return decorate(goal);
}

async function owned(userId: string, id: string) {
  const goal = await prisma.savingsGoal.findFirst({ where: { id, userId } });
  if (!goal) throw ApiError.notFound('Savings goal not found');
  return goal;
}

export async function deposit(userId: string, id: string, amount: number, note?: string) {
  const goal = await owned(userId, id);
  const newSaved = Number(goal.savedAmount) + amount;
  const reached = newSaved >= Number(goal.targetAmount);

  const [, updated] = await prisma.$transaction([
    prisma.savingsTransaction.create({
      data: { goalId: id, amount, type: SavingsTxnType.DEPOSIT, note },
    }),
    prisma.savingsGoal.update({
      where: { id },
      data: {
        savedAmount: { increment: amount },
        status: reached ? SavingsGoalStatus.COMPLETED : goal.status,
      },
      include: propertySelect,
    }),
  ]);

  if (reached && goal.status !== SavingsGoalStatus.COMPLETED) {
    await createNotification({
      userId,
      type: 'SYSTEM',
      title: 'Goal reached! 🎉',
      body: `You've saved enough for "${goal.title}". Time to make it real!`,
      push: true,
    }).catch(() => undefined);
  }

  return decorate(updated);
}

export async function withdraw(userId: string, id: string, amount: number) {
  const goal = await owned(userId, id);
  if (amount > Number(goal.savedAmount)) {
    throw ApiError.badRequest('Withdrawal exceeds saved balance');
  }
  const [, updated] = await prisma.$transaction([
    prisma.savingsTransaction.create({
      data: { goalId: id, amount, type: SavingsTxnType.WITHDRAWAL },
    }),
    prisma.savingsGoal.update({
      where: { id },
      data: { savedAmount: { decrement: amount }, status: SavingsGoalStatus.ACTIVE },
      include: propertySelect,
    }),
  ]);
  return decorate(updated);
}

export async function updateGoal(
  userId: string,
  id: string,
  input: Partial<CreateInput & { status: SavingsGoalStatus }>,
) {
  await owned(userId, id);
  const updated = await prisma.savingsGoal.update({
    where: { id },
    data: {
      ...(input.title !== undefined ? { title: input.title } : {}),
      ...(input.targetAmount !== undefined ? { targetAmount: input.targetAmount } : {}),
      ...(input.targetDate !== undefined ? { targetDate: input.targetDate } : {}),
      ...(input.autoSaveAmount !== undefined ? { autoSaveAmount: input.autoSaveAmount } : {}),
      ...(input.autoSaveFrequency !== undefined
        ? { autoSaveFrequency: input.autoSaveFrequency }
        : {}),
      ...(input.roundUpEnabled !== undefined ? { roundUpEnabled: input.roundUpEnabled } : {}),
      ...(input.status !== undefined ? { status: input.status } : {}),
    },
    include: propertySelect,
  });
  return decorate(updated);
}

export async function deleteGoal(userId: string, id: string) {
  await owned(userId, id);
  await prisma.savingsGoal.delete({ where: { id } });
  return { deleted: true };
}

export async function summary(userId: string) {
  const goals = await prisma.savingsGoal.findMany({
    where: { userId },
    include: propertySelect,
  });
  const decorated = goals.map(decorate);

  const totalSaved = decorated.reduce((s, g) => s + g.savedAmount, 0);
  const totalTarget = decorated.reduce((s, g) => s + g.targetAmount, 0);
  const projectedTotal = decorated.reduce((s, g) => s + g.projectedValue, 0);

  // This month's deposits across all goals.
  const startOfMonth = new Date();
  startOfMonth.setDate(1);
  startOfMonth.setHours(0, 0, 0, 0);
  const monthAgg = await prisma.savingsTransaction.aggregate({
    where: {
      type: SavingsTxnType.DEPOSIT,
      createdAt: { gte: startOfMonth },
      goal: { userId },
    },
    _sum: { amount: true },
  });

  return {
    totalSaved: Math.round(totalSaved * 100) / 100,
    totalTarget,
    projectedTotal: Math.round(projectedTotal * 100) / 100,
    estimatedEarnings: Math.round((projectedTotal - totalSaved) * 100) / 100,
    activeGoals: decorated.filter((g) => g.status === 'ACTIVE').length,
    completedGoals: decorated.filter((g) => g.status === 'COMPLETED').length,
    savedThisMonth: Number(monthAgg._sum.amount ?? 0),
    goals: decorated,
  };
}
