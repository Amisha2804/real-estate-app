import { z } from 'zod';

export const updateProfileSchema = z.object({
  body: z.object({
    fullName: z.string().trim().min(2).max(80).optional(),
    email: z.string().trim().email().optional(),
    bio: z.string().trim().max(500).optional(),
    avatarUrl: z.string().url().optional(),
    // Agent-only fields (ignored for regular users at the service layer):
    agencyName: z.string().trim().max(120).optional(),
    licenseNumber: z.string().trim().max(80).optional(),
    experienceYears: z.coerce.number().int().min(0).max(80).optional(),
    about: z.string().trim().max(1000).optional(),
    city: z.string().trim().max(80).optional(),
  }),
});

export const fcmTokenSchema = z.object({
  body: z.object({
    token: z.string().min(10),
    device: z.string().max(120).optional(),
  }),
});

export const idParamSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
});

export const propertyIdParamSchema = z.object({
  params: z.object({ propertyId: z.string().min(1) }),
});
