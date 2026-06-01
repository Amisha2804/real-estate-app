import { Router } from 'express';
import { validate } from '../../middleware/validate';
import { requireAuth } from '../../middleware/auth';
import { authLimiter } from '../../middleware/rateLimiter';
import * as controller from './auth.controller';
import {
  loginSchema,
  refreshSchema,
  registerSchema,
  sendOtpSchema,
  verifyOtpSchema,
} from './auth.validation';

const router = Router();

router.post('/register', authLimiter, validate(registerSchema), controller.register);
router.post('/login', authLimiter, validate(loginSchema), controller.login);
router.post('/otp/send', authLimiter, validate(sendOtpSchema), controller.sendOtp);
router.post('/otp/verify', authLimiter, validate(verifyOtpSchema), controller.verifyOtp);
router.post('/refresh', validate(refreshSchema), controller.refresh);
router.post('/logout', controller.logout);
router.get('/me', requireAuth, controller.me);

export default router;
