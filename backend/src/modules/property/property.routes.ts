import { Router } from 'express';
import { optionalAuth, requireAuth } from '../../middleware/auth';
import { requireAgent, requireAdmin } from '../../middleware/roles';
import { validate } from '../../middleware/validate';
import { upload } from '../../middleware/upload';
import * as controller from './property.controller';
import {
  addImageUrlsSchema,
  addVideoSchema,
  createPropertySchema,
  idParam,
  searchQuerySchema,
  slugParam,
  statusUpdateSchema,
  updatePropertySchema,
} from './property.validation';

const router = Router();

// ───── Public ─────
router.get('/', optionalAuth, validate(searchQuerySchema), controller.search);
router.get('/featured', controller.featured);

// ───── Agent (own listings) ─────  (declared before /:slug to avoid capture)
router.get('/mine/list', requireAuth, requireAgent, controller.listMine);
router.post('/', requireAuth, requireAgent, validate(createPropertySchema), controller.create);

router.patch('/:id', requireAuth, requireAgent, validate(updatePropertySchema), controller.update);
router.delete('/:id', requireAuth, requireAgent, validate(idParam), controller.remove);

// Media
router.post(
  '/:id/images',
  requireAuth,
  requireAgent,
  validate(idParam),
  upload.array('images', 30),
  controller.uploadImages,
);
router.post(
  '/:id/images/urls',
  requireAuth,
  requireAgent,
  validate(addImageUrlsSchema),
  controller.addImageUrls,
);
router.delete('/:id/images/:imageId', requireAuth, requireAgent, controller.deleteImage);
router.post('/:id/videos', requireAuth, requireAgent, validate(addVideoSchema), controller.addVideo);
router.delete('/:id/videos/:videoId', requireAuth, requireAgent, controller.deleteVideo);

// ───── Admin moderation ─────
router.patch(
  '/:id/status',
  requireAuth,
  requireAdmin,
  validate(statusUpdateSchema),
  controller.setStatus,
);

// ───── Public detail (slug or id) — keep last ─────
router.get('/:slug', optionalAuth, validate(slugParam), controller.getOne);

export default router;
