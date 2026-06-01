import { z } from 'zod';
import { OtpPurpose, Role } from '@prisma/client';

const phone = z
  .string()
  .trim()
  .regex(/^\+?[0-9]{7,15}$/, 'Enter a valid phone number');

const password = z.string().min(6, 'Password must be at least 6 characters').max(72);

export const registerSchema = z.object({
  body: z.object({
    fullName: z.string().trim().min(2).max(80),
    phone,
    email: z.string().trim().email().optional(),
    password,
    role: z.enum([Role.USER, Role.AGENT]).optional(),
  }),
});

export const loginSchema = z.object({
  body: z
    .object({
      phone: phone.optional(),
      email: z.string().trim().email().optional(),
      password,
    })
    .refine((d) => d.phone || d.email, {
      message: 'Provide either phone or email',
      path: ['phone'],
    }),
});

export const sendOtpSchema = z.object({
  body: z.object({
    phone,
    purpose: z
      .enum([
        OtpPurpose.LOGIN,
        OtpPurpose.SIGNUP,
        OtpPurpose.VERIFY_PHONE,
        OtpPurpose.RESET_PASSWORD,
      ])
      .default(OtpPurpose.LOGIN),
    fullName: z.string().trim().min(2).max(80).optional(), // used when signing up via OTP
  }),
});

export const verifyOtpSchema = z.object({
  body: z.object({
    phone,
    code: z.string().trim().min(4).max(8),
    purpose: z
      .enum([
        OtpPurpose.LOGIN,
        OtpPurpose.SIGNUP,
        OtpPurpose.VERIFY_PHONE,
        OtpPurpose.RESET_PASSWORD,
      ])
      .default(OtpPurpose.LOGIN),
    fullName: z.string().trim().min(2).max(80).optional(),
  }),
});

export const refreshSchema = z.object({
  body: z.object({
    refreshToken: z.string().optional(),
  }),
});
