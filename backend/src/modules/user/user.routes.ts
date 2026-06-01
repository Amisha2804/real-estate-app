import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import { upload } from '../../middleware/upload';
import * as controller from './user.controller';
import {
  fcmTokenSchema,
  idParamSchema,
  propertyIdParamSchema,
  updateProfileSchema,
} from './user.validation';

const router = Router();

// Authenticated "me" endpoints
router.patch('/me', requireAuth, validate(updateProfileSchema), controller.updateProfile);
router.post('/me/avatar', requireAuth, upload.single('avatar'), controller.uploadAvatar);

router.get('/me/favorites', requireAuth, controller.listFavorites);
router.post(
  '/me/favorites/:propertyId',
  requireAuth,
  validate(propertyIdParamSchema),
  controller.addFavorite,
);
router.delete(
  '/me/favorites/:propertyId',
  requireAuth,
  validate(propertyIdParamSchema),
  controller.removeFavorite,
);

router.get('/me/recently-viewed', requireAuth, controller.listRecentlyViewed);

router.post('/me/fcm-token', requireAuth, validate(fcmTokenSchema), controller.registerFcmToken);
router.delete('/me/fcm-token', requireAuth, validate(fcmTokenSchema), controller.removeFcmToken);

// Public profile (agent cards etc.)
router.get('/:id', validate(idParamSchema), controller.getPublicProfile);

export default router;
