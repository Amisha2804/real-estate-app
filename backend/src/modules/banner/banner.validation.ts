import { z } from 'zod';
import { BannerPosition } from '@prisma/client';

export const createBannerSchema = z.object({
  body: z.object({
    title: z.string().trim().min(2).max(120),
    imageUrl: z.string().url(),
    targetUrl: z.string().url().optional(),
    position: z.nativeEnum(BannerPosition).optional(),
    isActive: z.boolean().optional(),
    sortOrder: z.coerce.number().int().optional(),
    startsAt: z.coerce.date().optional(),
    endsAt: z.coerce.date().optional(),
  }),
});

export const updateBannerSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: createBannerSchema.shape.body.partial(),
});

export const listBannerSchema = z.object({
  query: z.object({ position: z.nativeEnum(BannerPosition).optional() }),
});

export const idParam = z.object({ params: z.object({ id: z.string().min(1) }) });
