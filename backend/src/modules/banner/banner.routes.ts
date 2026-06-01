import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { requireAdmin } from '../../middleware/roles';
import { validate } from '../../middleware/validate';
import * as controller from './banner.controller';
import {
  createBannerSchema,
  idParam,
  listBannerSchema,
  updateBannerSchema,
} from './banner.validation';

const router = Router();

router.get('/', validate(listBannerSchema), controller.listActive);

// Admin management
router.get('/all', requireAuth, requireAdmin, controller.listAll);
router.post('/', requireAuth, requireAdmin, validate(createBannerSchema), controller.create);
router.patch('/:id', requireAuth, requireAdmin, validate(updateBannerSchema), controller.update);
router.delete('/:id', requireAuth, requireAdmin, validate(idParam), controller.remove);

export default router;
