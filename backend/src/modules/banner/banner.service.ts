import { BannerPosition, Prisma } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';

/** Active banners for the storefront, respecting the scheduling window. */
export async function listActive(position?: BannerPosition) {
  const now = new Date();
  const where: Prisma.BannerWhereInput = {
    isActive: true,
    AND: [
      { OR: [{ startsAt: null }, { startsAt: { lte: now } }] },
      { OR: [{ endsAt: null }, { endsAt: { gte: now } }] },
    ],
    ...(position ? { position } : {}),
  };
  return prisma.banner.findMany({ where, orderBy: [{ sortOrder: 'asc' }, { createdAt: 'desc' }] });
}

export async function listAll() {
  return prisma.banner.findMany({ orderBy: [{ sortOrder: 'asc' }, { createdAt: 'desc' }] });
}

export async function createBanner(input: Prisma.BannerCreateInput) {
  return prisma.banner.create({ data: input });
}

export async function updateBanner(id: string, input: Prisma.BannerUpdateInput) {
  if (!(await prisma.banner.findUnique({ where: { id } }))) {
    throw ApiError.notFound('Banner not found');
  }
  return prisma.banner.update({ where: { id }, data: input });
}

export async function deleteBanner(id: string) {
  await prisma.banner.delete({ where: { id } });
  return { deleted: true };
}
