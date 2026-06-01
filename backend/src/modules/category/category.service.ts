import { prisma } from '../../config/prisma';
import { ApiError } from '../../utils/ApiError';
import { slugify } from '../../utils/slug';

export async function listCategories(opts: { includeInactive?: boolean } = {}) {
  return prisma.category.findMany({
    where: opts.includeInactive ? {} : { isActive: true },
    orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }],
    include: { _count: { select: { properties: true } } },
  });
}

export async function createCategory(input: {
  name: string;
  icon?: string;
  description?: string;
  sortOrder?: number;
  isActive?: boolean;
}) {
  let slug = slugify(input.name);
  const exists = await prisma.category.findUnique({ where: { slug } });
  if (exists) slug = `${slug}-${Date.now().toString(36)}`;

  return prisma.category.create({ data: { ...input, slug } });
}

export async function updateCategory(
  id: string,
  input: Partial<{
    name: string;
    icon: string;
    description: string;
    sortOrder: number;
    isActive: boolean;
  }>,
) {
  const category = await prisma.category.findUnique({ where: { id } });
  if (!category) throw ApiError.notFound('Category not found');
  return prisma.category.update({ where: { id }, data: input });
}

export async function deleteCategory(id: string) {
  const inUse = await prisma.property.count({ where: { categoryId: id } });
  if (inUse > 0) {
    throw ApiError.conflict(
      `Cannot delete: ${inUse} properties use this category. Reassign them first.`,
    );
  }
  await prisma.category.delete({ where: { id } });
  return { deleted: true };
}
