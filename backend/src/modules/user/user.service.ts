import { Prisma, Role } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { getPagination, buildMeta } from '../../utils/pagination';
import { publicUserSelect, agentCardSelect } from './user.select';
import { propertyCardSelect } from '../property/property.select';

interface UpdateProfileInput {
  fullName?: string;
  email?: string;
  bio?: string;
  avatarUrl?: string;
  agencyName?: string;
  licenseNumber?: string;
  experienceYears?: number;
  about?: string;
  city?: string;
}

export async function updateProfile(userId: string, role: Role, input: UpdateProfileInput) {
  const userData: Prisma.UserUpdateInput = {};
  if (input.fullName !== undefined) userData.fullName = input.fullName;
  if (input.email !== undefined) userData.email = input.email;
  if (input.bio !== undefined) userData.bio = input.bio;
  if (input.avatarUrl !== undefined) userData.avatarUrl = input.avatarUrl;

  // Agent-specific fields update the AgentProfile (created on demand).
  if (role === Role.AGENT || role === Role.ADMIN) {
    const agentFields = {
      ...(input.agencyName !== undefined ? { agencyName: input.agencyName } : {}),
      ...(input.licenseNumber !== undefined ? { licenseNumber: input.licenseNumber } : {}),
      ...(input.experienceYears !== undefined
        ? { experienceYears: input.experienceYears }
        : {}),
      ...(input.about !== undefined ? { about: input.about } : {}),
      ...(input.city !== undefined ? { city: input.city } : {}),
    };
    if (Object.keys(agentFields).length > 0) {
      userData.agentProfile = {
        upsert: { create: agentFields, update: agentFields },
      };
    }
  }

  return prisma.user.update({
    where: { id: userId },
    data: userData,
    select: publicUserSelect,
  });
}

export async function setAvatar(userId: string, avatarUrl: string) {
  return prisma.user.update({
    where: { id: userId },
    data: { avatarUrl },
    select: publicUserSelect,
  });
}

export async function getPublicProfile(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: {
      ...agentCardSelect,
      bio: true,
      role: true,
      createdAt: true,
      _count: { select: { properties: true } },
    },
  });
  if (!user) throw ApiError.notFound('User not found');
  return user;
}

// ───────────────── Favorites ─────────────────

export async function listFavorites(userId: string, query: { page?: unknown; limit?: unknown }) {
  const { page, limit, skip } = getPagination(query);
  const [rows, total] = await Promise.all([
    prisma.favorite.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
      select: { createdAt: true, property: { select: propertyCardSelect } },
    }),
    prisma.favorite.count({ where: { userId } }),
  ]);
  return { items: rows.map((r) => r.property), meta: buildMeta(total, page, limit) };
}

export async function addFavorite(userId: string, propertyId: string) {
  const property = await prisma.property.findUnique({
    where: { id: propertyId },
    select: { id: true },
  });
  if (!property) throw ApiError.notFound('Property not found');

  await prisma.favorite.upsert({
    where: { userId_propertyId: { userId, propertyId } },
    create: { userId, propertyId },
    update: {},
  });
  return { propertyId, favorited: true };
}

export async function removeFavorite(userId: string, propertyId: string) {
  await prisma.favorite.deleteMany({ where: { userId, propertyId } });
  return { propertyId, favorited: false };
}

// ───────────────── Recently viewed ─────────────────

export async function listRecentlyViewed(userId: string, limit = 20) {
  const rows = await prisma.recentlyViewed.findMany({
    where: { userId },
    orderBy: { viewedAt: 'desc' },
    take: Math.min(limit, 50),
    select: { viewedAt: true, property: { select: propertyCardSelect } },
  });
  return rows.map((r) => r.property);
}

// ───────────────── FCM tokens ─────────────────

export async function registerFcmToken(userId: string, token: string, device?: string) {
  await prisma.fcmToken.upsert({
    where: { token },
    create: { userId, token, device },
    update: { userId, device },
  });
  return { registered: true };
}

export async function removeFcmToken(userId: string, token: string) {
  await prisma.fcmToken.deleteMany({ where: { userId, token } });
  return { removed: true };
}
