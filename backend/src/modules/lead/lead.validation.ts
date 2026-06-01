import { z } from 'zod';
import { LeadStatus } from '@prisma/client';

export const createLeadSchema = z.object({
  body: z
    .object({
      propertyId: z.string().optional(),
      agentId: z.string().optional(),
      name: z.string().trim().min(2).max(80),
      phone: z
        .string()
        .trim()
        .regex(/^\+?[0-9]{7,15}$/, 'Enter a valid phone number'),
      email: z.string().trim().email().optional(),
      message: z.string().trim().max(1000).optional(),
      source: z.string().trim().max(40).optional(),
    })
    .refine((d) => d.propertyId || d.agentId, {
      message: 'Provide a propertyId or agentId',
      path: ['propertyId'],
    }),
});

export const updateLeadSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    status: z.nativeEnum(LeadStatus),
  }),
});

export const listLeadSchema = z.object({
  query: z.object({
    status: z.nativeEnum(LeadStatus).optional(),
    page: z.coerce.number().int().optional(),
    limit: z.coerce.number().int().optional(),
  }),
});
