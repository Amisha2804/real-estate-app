import { Router } from 'express';
import { requireAuth, optionalAuth } from '../../middleware/auth';
import { requireAdmin } from '../../middleware/roles';
import { validate } from '../../middleware/validate';
import * as controller from './category.controller';
import {
  categoryIdSchema,
  createCategorySchema,
  updateCategorySchema,
} from './category.validation';

const router = Router();

router.get('/', optionalAuth, controller.listCategories);

// Admin management
router.post('/', requireAuth, requireAdmin, validate(createCategorySchema), controller.createCategory);
router.patch(
  '/:id',
  requireAuth,
  requireAdmin,
  validate(updateCategorySchema),
  controller.updateCategory,
);
router.delete(
  '/:id',
  requireAuth,
  requireAdmin,
  validate(categoryIdSchema),
  controller.deleteCategory,
);

export default router;
