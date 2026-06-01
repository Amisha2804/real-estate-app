import { BannerPosition } from '@prisma/client';
import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import * as service from './banner.service';

export const listActive = asyncHandler(async (req, res) => {
  const banners = await service.listActive(req.query.position as BannerPosition | undefined);
  return sendSuccess(res, banners, 'Banners');
});

export const listAll = asyncHandler(async (_req, res) => {
  const banners = await service.listAll();
  return sendSuccess(res, banners, 'All banners');
});

export const create = asyncHandler(async (req, res) => {
  const banner = await service.createBanner(req.body);
  return sendCreated(res, banner, 'Banner created');
});

export const update = asyncHandler(async (req, res) => {
  const banner = await service.updateBanner(req.params.id, req.body);
  return sendSuccess(res, banner, 'Banner updated');
});

export const remove = asyncHandler(async (req, res) => {
  const result = await service.deleteBanner(req.params.id);
  return sendSuccess(res, result, 'Banner deleted');
});
