import { z } from 'zod';
import { VisitStatus } from '@prisma/client';

export const scheduleVisitSchema = z.object({
  body: z.object({
    propertyId: z.string().min(1),
    scheduledAt: z.coerce.date().refine((d) => d.getTime() > Date.now(), {
      message: 'Visit time must be in the future',
    }),
    note: z.string().trim().max(500).optional(),
  }),
});

export const updateVisitSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    status: z.nativeEnum(VisitStatus).optional(),
    scheduledAt: z.coerce.date().optional(),
    note: z.string().trim().max(500).optional(),
  }),
});
