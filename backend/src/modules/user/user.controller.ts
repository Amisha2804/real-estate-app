import { asyncHandler } from '../../utils/asyncHandler';
import { sendSuccess } from '../../utils/ApiResponse';
import { ApiError } from '../../utils/ApiError';
import { publicUrl } from '../../middleware/upload';
import * as userService from './user.service';

export const updateProfile = asyncHandler(async (req, res) => {
  const user = await userService.updateProfile(req.user!.id, req.user!.role, req.body);
  return sendSuccess(res, user, 'Profile updated');
});

export const uploadAvatar = asyncHandler(async (req, res) => {
  if (!req.file) throw ApiError.badRequest('No file uploaded');
  const url = publicUrl(req, req.file.filename);
  const user = await userService.setAvatar(req.user!.id, url);
  return sendSuccess(res, user, 'Avatar updated');
});

export const getPublicProfile = asyncHandler(async (req, res) => {
  const user = await userService.getPublicProfile(req.params.id);
  return sendSuccess(res, user, 'User profile');
});

export const listFavorites = asyncHandler(async (req, res) => {
  const { items, meta } = await userService.listFavorites(req.user!.id, req.query);
  return sendSuccess(res, items, 'Favorites', 200, meta);
});

export const addFavorite = asyncHandler(async (req, res) => {
  const result = await userService.addFavorite(req.user!.id, req.params.propertyId);
  return sendSuccess(res, result, 'Added to favorites');
});

export const removeFavorite = asyncHandler(async (req, res) => {
  const result = await userService.removeFavorite(req.user!.id, req.params.propertyId);
  return sendSuccess(res, result, 'Removed from favorites');
});

export const listRecentlyViewed = asyncHandler(async (req, res) => {
  const items = await userService.listRecentlyViewed(req.user!.id);
  return sendSuccess(res, items, 'Recently viewed');
});

export const registerFcmToken = asyncHandler(async (req, res) => {
  const result = await userService.registerFcmToken(
    req.user!.id,
    req.body.token,
    req.body.device,
  );
  return sendSuccess(res, result, 'Device registered for push notifications');
});

export const removeFcmToken = asyncHandler(async (req, res) => {
  const result = await userService.removeFcmToken(req.user!.id, req.body.token);
  return sendSuccess(res, result, 'Device unregistered');
});
