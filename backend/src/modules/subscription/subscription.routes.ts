import { Router } from 'express';
import { optionalAuth, requireAuth } from '../../middleware/auth';
import { requireAdmin, requireAgent } from '../../middleware/roles';
import { validate } from '../../middleware/validate';
import * as controller from './subscription.controller';
import {
  createPlanSchema,
  idParam,
  subscribeSchema,
  updatePlanSchema,
} from './subscription.validation';

const router = Router();

// Plans (public catalogue)
router.get('/plans', optionalAuth, controller.listPlans);

// Admin plan management
router.post('/plans', requireAuth, requireAdmin, validate(createPlanSchema), controller.createPlan);
router.patch('/plans/:id', requireAuth, requireAdmin, validate(updatePlanSchema), controller.updatePlan);
router.delete('/plans/:id', requireAuth, requireAdmin, validate(idParam), controller.deletePlan);

// Agent subscriptions
router.get('/me', requireAuth, requireAgent, controller.mySubscription);
router.post('/subscribe', requireAuth, requireAgent, validate(subscribeSchema), controller.subscribe);
router.post('/:id/cancel', requireAuth, requireAgent, validate(idParam), controller.cancel);

export default router;
