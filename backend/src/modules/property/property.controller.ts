import { PropertyStatus } from '@prisma/client';
import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import { ApiError } from '../../utils/ApiError';
import { publicUrl } from '../../middleware/upload';
import * as service from './property.service';

export const search = asyncHandler(async (req, res) => {
  const { items, meta } = await service.search(req.query as never);
  return sendSuccess(res, items, 'Properties', 200, meta);
});

export const featured = asyncHandler(async (req, res) => {
  const limit = Number(req.query.limit ?? 10);
  const items = await service.getFeatured(limit);
  return sendSuccess(res, items, 'Featured properties');
});

export const getOne = asyncHandler(async (req, res) => {
  const property = await service.getOne(req.params.slug, req.user);
  return sendSuccess(res, property, 'Property detail');
});

export const create = asyncHandler(async (req, res) => {
  const property = await service.createProperty(req.user!.id, req.body);
  return sendCreated(res, property, 'Property submitted for review');
});

export const update = asyncHandler(async (req, res) => {
  const property = await service.updateProperty(req.params.id, req.user!, req.body);
  return sendSuccess(res, property, 'Property updated');
});

export const remove = asyncHandler(async (req, res) => {
  const result = await service.deleteProperty(req.params.id, req.user!);
  return sendSuccess(res, result, 'Property deleted');
});

export const listMine = asyncHandler(async (req, res) => {
  const { items, meta } = await service.listMine(req.user!.id, req.query as never);
  return sendSuccess(res, items, 'My properties', 200, meta);
});

export const uploadImages = asyncHandler(async (req, res) => {
  const files = (req.files as Express.Multer.File[]) ?? [];
  if (files.length === 0) throw ApiError.badRequest('No images uploaded');
  const urls = files.map((f) => publicUrl(req, f.filename));
  const images = await service.addImages(req.params.id, req.user!, urls);
  return sendCreated(res, images, 'Images uploaded');
});

export const addImageUrls = asyncHandler(async (req, res) => {
  const images = await service.addImages(req.params.id, req.user!, req.body.urls);
  return sendCreated(res, images, 'Images added');
});

export const deleteImage = asyncHandler(async (req, res) => {
  const result = await service.deleteImage(req.params.id, req.params.imageId, req.user!);
  return sendSuccess(res, result, 'Image deleted');
});

export const addVideo = asyncHandler(async (req, res) => {
  const video = await service.addVideo(req.params.id, req.user!, req.body);
  return sendCreated(res, video, 'Video added');
});

export const deleteVideo = asyncHandler(async (req, res) => {
  const result = await service.deleteVideo(req.params.id, req.params.videoId, req.user!);
  return sendSuccess(res, result, 'Video deleted');
});

export const setStatus = asyncHandler(async (req, res) => {
  const property = await service.setStatus(
    req.params.id,
    req.user!.id,
    req.body.status as PropertyStatus,
    req.body.rejectionReason,
  );
  return sendSuccess(res, property, 'Property status updated');
});
