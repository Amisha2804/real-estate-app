import { asyncHandler } from '../../utils/asyncHandler';
import { sendSuccess } from '../../utils/ApiResponse';
import { prisma } from '../../config/prisma';
import { buildMeta, getPagination } from '../../utils/pagination';

export const list = asyncHandler(async (req, res) => {
  const { page, limit, skip } = getPagination(req.query);
  const where = { userId: req.user!.id };
  const [items, total, unread] = await Promise.all([
    prisma.notification.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip,
      take: limit,
    }),
    prisma.notification.count({ where }),
    prisma.notification.count({ where: { ...where, isRead: false } }),
  ]);
  return sendSuccess(res, items, 'Notifications', 200, { ...buildMeta(total, page, limit), unread });
});

export const unreadCount = asyncHandler(async (req, res) => {
  const count = await prisma.notification.count({
    where: { userId: req.user!.id, isRead: false },
  });
  return sendSuccess(res, { count }, 'Unread count');
});

export const markRead = asyncHandler(async (req, res) => {
  await prisma.notification.updateMany({
    where: { id: req.params.id, userId: req.user!.id },
    data: { isRead: true },
  });
  return sendSuccess(res, { read: true }, 'Marked as read');
});

export const markAllRead = asyncHandler(async (req, res) => {
  await prisma.notification.updateMany({
    where: { userId: req.user!.id, isRead: false },
    data: { isRead: true },
  });
  return sendSuccess(res, { read: true }, 'All notifications marked as read');
});
