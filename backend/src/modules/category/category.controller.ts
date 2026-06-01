import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import * as service from './category.service';

export const listCategories = asyncHandler(async (req, res) => {
  const includeInactive = req.user?.role === 'ADMIN' && req.query.all === 'true';
  const items = await service.listCategories({ includeInactive });
  return sendSuccess(res, items, 'Categories');
});

export const createCategory = asyncHandler(async (req, res) => {
  const category = await service.createCategory(req.body);
  return sendCreated(res, category, 'Category created');
});

export const updateCategory = asyncHandler(async (req, res) => {
  const category = await service.updateCategory(req.params.id, req.body);
  return sendSuccess(res, category, 'Category updated');
});

export const deleteCategory = asyncHandler(async (req, res) => {
  const result = await service.deleteCategory(req.params.id);
  return sendSuccess(res, result, 'Category deleted');
});
