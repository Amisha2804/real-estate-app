import { Prisma } from '@prisma/client';

/** Fields safe to expose for the authenticated user / public profiles. */
export const publicUserSelect = {
  id: true,
  role: true,
  fullName: true,
  email: true,
  phone: true,
  avatarUrl: true,
  bio: true,
  isActive: true,
  isPhoneVerified: true,
  isEmailVerified: true,
  createdAt: true,
} satisfies Prisma.UserSelect;

/** Lightweight agent card for property listings / contact widgets. */
export const agentCardSelect = {
  id: true,
  fullName: true,
  avatarUrl: true,
  phone: true,
  email: true,
  agentProfile: {
    select: {
      agencyName: true,
      isVerified: true,
      ratingAvg: true,
      ratingCount: true,
      experienceYears: true,
    },
  },
} satisfies Prisma.UserSelect;
