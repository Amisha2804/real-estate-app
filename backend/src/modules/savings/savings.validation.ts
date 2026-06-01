import { z } from 'zod';
import { SavingsFrequency, SavingsGoalStatus } from '@prisma/client';

export const createGoalSchema = z.object({
  body: z
    .object({
      title: z.string().trim().min(2).max(120),
      propertyId: z.string().optional(),
      targetAmount: z.coerce.number().positive().optional(),
      targetDate: z.coerce.date().optional(),
      autoSaveAmount: z.coerce.number().positive().optional(),
      autoSaveFrequency: z.nativeEnum(SavingsFrequency).optional(),
      roundUpEnabled: z.boolean().optional(),
      interestRate: z.coerce.number().min(0).max(20).optional(),
    })
    .refine((d) => d.targetAmount != null || d.propertyId != null, {
      message: 'Provide a targetAmount or link a propertyId',
      path: ['targetAmount'],
    }),
});

export const updateGoalSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    title: z.string().trim().min(2).max(120).optional(),
    targetAmount: z.coerce.number().positive().optional(),
    targetDate: z.coerce.date().optional(),
    autoSaveAmount: z.coerce.number().positive().optional(),
    autoSaveFrequency: z.nativeEnum(SavingsFrequency).optional(),
    roundUpEnabled: z.boolean().optional(),
    status: z.nativeEnum(SavingsGoalStatus).optional(),
  }),
});

export const depositSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    amount: z.coerce.number().positive(),
    note: z.string().trim().max(140).optional(),
  }),
});

export const withdrawSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({ amount: z.coerce.number().positive() }),
});

export const idParam = z.object({ params: z.object({ id: z.string().min(1) }) });
