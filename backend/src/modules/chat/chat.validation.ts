import { z } from 'zod';

export const startConversationSchema = z.object({
  body: z.object({
    targetUserId: z.string().min(1),
    propertyId: z.string().optional(),
  }),
});

export const sendMessageSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    content: z.string().trim().min(1).max(2000),
    attachmentUrl: z.string().url().optional(),
  }),
});

export const conversationIdSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
});
