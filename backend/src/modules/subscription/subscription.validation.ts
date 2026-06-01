import { z } from 'zod';
import { SubscriptionInterval } from '@prisma/client';

export const createPlanSchema = z.object({
  body: z.object({
    name: z.string().trim().min(2).max(60),
    priceCents: z.coerce.number().int().min(0),
    currency: z.string().trim().length(3).optional(),
    interval: z.nativeEnum(SubscriptionInterval).optional(),
    listingLimit: z.coerce.number().int().min(1).max(100000).optional(),
    features: z.array(z.string().trim().max(120)).max(30).optional(),
    isActive: z.boolean().optional(),
    sortOrder: z.coerce.number().int().optional(),
  }),
});

export const updatePlanSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: createPlanSchema.shape.body.partial(),
});

export const subscribeSchema = z.object({
  body: z.object({
    planId: z.string().min(1),
    autoRenew: z.boolean().optional(),
  }),
});

export const idParam = z.object({ params: z.object({ id: z.string().min(1) }) });
