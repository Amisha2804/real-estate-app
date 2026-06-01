import { z } from 'zod';
import { NotificationType, PropertyStatus, Role } from '@prisma/client';

export const listUsersSchema = z.object({
  query: z.object({
    role: z.nativeEnum(Role).optional(),
    q: z.string().trim().optional(),
    isActive: z.enum(['true', 'false']).optional(),
    page: z.coerce.number().int().optional(),
    limit: z.coerce.number().int().optional(),
  }),
});

export const userIdParam = z.object({ params: z.object({ id: z.string().min(1) }) });

export const updateUserSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    isActive: z.boolean().optional(),
    role: z.nativeEnum(Role).optional(),
  }),
});

export const verifyAgentSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({ isVerified: z.boolean() }),
});

export const moderatePropertySchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    status: z.nativeEnum(PropertyStatus),
    rejectionReason: z.string().trim().max(500).optional(),
  }),
});

export const listPropertiesSchema = z.object({
  query: z.object({
    status: z.nativeEnum(PropertyStatus).optional(),
    q: z.string().trim().optional(),
    page: z.coerce.number().int().optional(),
    limit: z.coerce.number().int().optional(),
  }),
});

export const broadcastSchema = z.object({
  body: z.object({
    title: z.string().trim().min(2).max(120),
    body: z.string().trim().min(2).max(500),
    type: z.nativeEnum(NotificationType).optional(),
    role: z.nativeEnum(Role).optional(), // target a segment; omit for everyone
    userIds: z.array(z.string()).max(5000).optional(),
  }),
});
