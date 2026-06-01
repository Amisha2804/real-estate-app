import { Prisma, PropertyStatus, Role } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { uniqueSlug } from '../../utils/slug';
import { buildMeta, getPagination } from '../../utils/pagination';
import { propertyCardSelect, propertyDetailSelect } from './property.select';
import { createNotification } from '../../services/notification.service';

type SearchQuery = {
  q?: string;
  listingType?: Prisma.PropertyWhereInput['listingType'];
  propertyType?: Prisma.PropertyWhereInput['propertyType'];
  city?: string;
  state?: string;
  locality?: string;
  minPrice?: number;
  maxPrice?: number;
  bedrooms?: number;
  bathrooms?: number;
  minArea?: number;
  maxArea?: number;
  furnishing?: Prisma.PropertyWhereInput['furnishing'];
  amenities?: string;
  categoryId?: string;
  categorySlug?: string;
  agentId?: string;
  isFeatured?: 'true' | 'false';
  lat?: number;
  lng?: number;
  radiusKm?: number;
  sort?: 'newest' | 'price_asc' | 'price_desc' | 'popular' | 'area_desc';
  page?: number;
  limit?: number;
};

function buildOrderBy(sort?: string): Prisma.PropertyOrderByWithRelationInput {
  switch (sort) {
    case 'price_asc':
      return { price: 'asc' };
    case 'price_desc':
      return { price: 'desc' };
    case 'popular':
      return { viewsCount: 'desc' };
    case 'area_desc':
      return { areaSqft: 'desc' };
    case 'newest':
    default:
      return { createdAt: 'desc' };
  }
}

/** Build the Prisma `where` filter from search params. Public callers only see APPROVED. */
function buildWhere(query: SearchQuery, opts: { publicOnly: boolean }): Prisma.PropertyWhereInput {
  const where: Prisma.PropertyWhereInput = {};
  const and: Prisma.PropertyWhereInput[] = [];

  if (opts.publicOnly) where.status = PropertyStatus.APPROVED;
  if (query.agentId) where.agentId = query.agentId;
  if (query.listingType) where.listingType = query.listingType;
  if (query.propertyType) where.propertyType = query.propertyType;
  if (query.furnishing) where.furnishing = query.furnishing;
  if (query.categoryId) where.categoryId = query.categoryId;
  if (query.isFeatured) where.isFeatured = query.isFeatured === 'true';

  if (query.city) where.city = { equals: query.city, mode: 'insensitive' };
  if (query.state) where.state = { equals: query.state, mode: 'insensitive' };
  if (query.locality) where.locality = { contains: query.locality, mode: 'insensitive' };

  if (query.categorySlug) where.category = { slug: query.categorySlug };

  if (query.minPrice != null || query.maxPrice != null) {
    where.price = {
      ...(query.minPrice != null ? { gte: query.minPrice } : {}),
      ...(query.maxPrice != null ? { lte: query.maxPrice } : {}),
    };
  }
  if (query.minArea != null || query.maxArea != null) {
    where.areaSqft = {
      ...(query.minArea != null ? { gte: query.minArea } : {}),
      ...(query.maxArea != null ? { lte: query.maxArea } : {}),
    };
  }
  if (query.bedrooms != null) where.bedrooms = { gte: query.bedrooms };
  if (query.bathrooms != null) where.bathrooms = { gte: query.bathrooms };

  if (query.amenities) {
    const list = query.amenities
      .split(',')
      .map((a) => a.trim())
      .filter(Boolean);
    if (list.length) where.amenities = { hasEvery: list };
  }

  if (query.q) {
    and.push({
      OR: [
        { title: { contains: query.q, mode: 'insensitive' } },
        { description: { contains: query.q, mode: 'insensitive' } },
        { city: { contains: query.q, mode: 'insensitive' } },
        { locality: { contains: query.q, mode: 'insensitive' } },
        { addressLine: { contains: query.q, mode: 'insensitive' } },
      ],
    });
  }

  // Geo "nearby" via a bounding box (good enough without PostGIS).
  if (query.lat != null && query.lng != null && query.radiusKm != null) {
    const latDelta = query.radiusKm / 111; // ~111 km per degree latitude
    const lngDelta = query.radiusKm / (111 * Math.max(0.01, Math.cos((query.lat * Math.PI) / 180)));
    and.push({
      latitude: { gte: query.lat - latDelta, lte: query.lat + latDelta },
      longitude: { gte: query.lng - lngDelta, lte: query.lng + lngDelta },
    });
  }

  if (and.length) where.AND = and;
  return where;
}

export async function search(query: SearchQuery) {
  const { page, limit, skip } = getPagination(query);
  const where = buildWhere(query, { publicOnly: true });
  const [items, total] = await Promise.all([
    prisma.property.findMany({
      where,
      orderBy: buildOrderBy(query.sort),
      skip,
      take: limit,
      select: propertyCardSelect,
    }),
    prisma.property.count({ where }),
  ]);
  return { items, meta: buildMeta(total, page, limit) };
}

export async function getFeatured(limit = 10) {
  return prisma.property.findMany({
    where: { status: PropertyStatus.APPROVED, isFeatured: true },
    orderBy: { createdAt: 'desc' },
    take: Math.min(limit, 30),
    select: propertyCardSelect,
  });
}

/** Detail view by slug or id. Records a view + recently-viewed for logged-in users. */
export async function getOne(slugOrId: string, viewer?: { id: string; role: Role }) {
  const property = await prisma.property.findFirst({
    where: { OR: [{ slug: slugOrId }, { id: slugOrId }] },
    select: { ...propertyDetailSelect, agentId: true },
  });
  if (!property) throw ApiError.notFound('Property not found');

  const isOwnerOrAdmin =
    viewer && (viewer.role === Role.ADMIN || viewer.id === property.agentId);
  if (property.status !== PropertyStatus.APPROVED && !isOwnerOrAdmin) {
    throw ApiError.notFound('Property not found');
  }

  // Track engagement (best-effort, never blocks the response).
  void prisma.property
    .update({ where: { id: property.id }, data: { viewsCount: { increment: 1 } } })
    .catch(() => undefined);

  let isFavorited = false;
  if (viewer) {
    void prisma.recentlyViewed
      .upsert({
        where: { userId_propertyId: { userId: viewer.id, propertyId: property.id } },
        create: { userId: viewer.id, propertyId: property.id },
        update: { viewedAt: new Date() },
      })
      .catch(() => undefined);
    const fav = await prisma.favorite.findUnique({
      where: { userId_propertyId: { userId: viewer.id, propertyId: property.id } },
      select: { id: true },
    });
    isFavorited = Boolean(fav);
  }

  return { ...property, isFavorited };
}

interface CreateInput {
  title: string;
  description: string;
  listingType: Prisma.PropertyCreateInput['listingType'];
  propertyType: Prisma.PropertyCreateInput['propertyType'];
  price: number;
  areaSqft: number;
  addressLine: string;
  city: string;
  state: string;
  imageUrls?: string[];
  videoUrls?: string[];
  categoryId?: string;
  [key: string]: unknown;
}

export async function createProperty(agentId: string, input: CreateInput) {
  const { imageUrls, videoUrls, categoryId, ...rest } = input;

  const data: Prisma.PropertyCreateInput = {
    ...(rest as Prisma.PropertyCreateInput),
    slug: uniqueSlug(input.title),
    agent: { connect: { id: agentId } },
    status: PropertyStatus.PENDING, // requires admin approval before going live
    ...(categoryId ? { category: { connect: { id: categoryId } } } : {}),
    ...(imageUrls && imageUrls.length
      ? {
          images: {
            create: imageUrls.map((url, i) => ({ url, isPrimary: i === 0, sortOrder: i })),
          },
        }
      : {}),
    ...(videoUrls && videoUrls.length
      ? { videos: { create: videoUrls.map((url) => ({ url })) } }
      : {}),
  };

  return prisma.property.create({ data, select: propertyDetailSelect });
}

async function assertOwnership(propertyId: string, user: { id: string; role: Role }) {
  const property = await prisma.property.findUnique({
    where: { id: propertyId },
    select: { id: true, agentId: true },
  });
  if (!property) throw ApiError.notFound('Property not found');
  if (user.role !== Role.ADMIN && property.agentId !== user.id) {
    throw ApiError.forbidden('You can only manage your own properties');
  }
  return property;
}

export async function updateProperty(
  propertyId: string,
  user: { id: string; role: Role },
  input: Record<string, unknown>,
) {
  await assertOwnership(propertyId, user);
  const { categoryId, imageUrls, videoUrls, ...rest } = input;

  const data: Prisma.PropertyUpdateInput = { ...(rest as Prisma.PropertyUpdateInput) };
  if (categoryId !== undefined) {
    data.category = categoryId ? { connect: { id: categoryId as string } } : { disconnect: true };
  }
  // Edits by an agent send the listing back to PENDING for re-approval.
  if (user.role !== Role.ADMIN) {
    data.status = PropertyStatus.PENDING;
    data.rejectionReason = null;
  }

  return prisma.property.update({ where: { id: propertyId }, data, select: propertyDetailSelect });
}

export async function deleteProperty(propertyId: string, user: { id: string; role: Role }) {
  await assertOwnership(propertyId, user);
  await prisma.property.delete({ where: { id: propertyId } });
  return { deleted: true };
}

export async function listMine(agentId: string, query: SearchQuery & { status?: PropertyStatus }) {
  const { page, limit, skip } = getPagination(query);
  const where: Prisma.PropertyWhereInput = { agentId };
  if (query.status) where.status = query.status;

  const [items, total] = await Promise.all([
    prisma.property.findMany({
      where,
      orderBy: buildOrderBy(query.sort),
      skip,
      take: limit,
      select: propertyCardSelect,
    }),
    prisma.property.count({ where }),
  ]);
  return { items, meta: buildMeta(total, page, limit) };
}

// ───────────────── Media management ─────────────────

export async function addImages(propertyId: string, user: { id: string; role: Role }, urls: string[]) {
  await assertOwnership(propertyId, user);
  const existing = await prisma.propertyImage.count({ where: { propertyId } });
  await prisma.propertyImage.createMany({
    data: urls.map((url, i) => ({
      propertyId,
      url,
      isPrimary: existing === 0 && i === 0,
      sortOrder: existing + i,
    })),
  });
  return prisma.propertyImage.findMany({
    where: { propertyId },
    orderBy: [{ isPrimary: 'desc' }, { sortOrder: 'asc' }],
  });
}

export async function deleteImage(
  propertyId: string,
  imageId: string,
  user: { id: string; role: Role },
) {
  await assertOwnership(propertyId, user);
  await prisma.propertyImage.deleteMany({ where: { id: imageId, propertyId } });
  return { deleted: true };
}

export async function addVideo(
  propertyId: string,
  user: { id: string; role: Role },
  video: { url: string; thumbnailUrl?: string; title?: string },
) {
  await assertOwnership(propertyId, user);
  return prisma.propertyVideo.create({ data: { propertyId, ...video } });
}

export async function deleteVideo(
  propertyId: string,
  videoId: string,
  user: { id: string; role: Role },
) {
  await assertOwnership(propertyId, user);
  await prisma.propertyVideo.deleteMany({ where: { id: videoId, propertyId } });
  return { deleted: true };
}

// ───────────────── Admin moderation ─────────────────

export async function setStatus(
  propertyId: string,
  adminId: string,
  status: PropertyStatus,
  rejectionReason?: string,
) {
  const property = await prisma.property.findUnique({
    where: { id: propertyId },
    select: { id: true, agentId: true, title: true },
  });
  if (!property) throw ApiError.notFound('Property not found');

  const updated = await prisma.property.update({
    where: { id: propertyId },
    data: {
      status,
      rejectionReason: status === PropertyStatus.REJECTED ? rejectionReason ?? 'Not specified' : null,
      approvedAt: status === PropertyStatus.APPROVED ? new Date() : null,
      approvedById: status === PropertyStatus.APPROVED ? adminId : null,
      isVerified: status === PropertyStatus.APPROVED,
    },
    select: propertyDetailSelect,
  });

  if (status === PropertyStatus.APPROVED || status === PropertyStatus.REJECTED) {
    await createNotification({
      userId: property.agentId,
      type: status === PropertyStatus.APPROVED ? 'PROPERTY_APPROVED' : 'PROPERTY_REJECTED',
      title: status === PropertyStatus.APPROVED ? 'Listing approved 🎉' : 'Listing needs changes',
      body:
        status === PropertyStatus.APPROVED
          ? `"${property.title}" is now live.`
          : `"${property.title}" was rejected: ${rejectionReason ?? 'Please review and resubmit.'}`,
      data: { propertyId },
      push: true,
    }).catch(() => undefined);
  }

  return updated;
}
