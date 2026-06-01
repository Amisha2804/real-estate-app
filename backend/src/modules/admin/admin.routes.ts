import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { requireAdmin } from '../../middleware/roles';
import { validate } from '../../middleware/validate';
import * as controller from './admin.controller';
import {
  broadcastSchema,
  listPropertiesSchema,
  listUsersSchema,
  moderatePropertySchema,
  updateUserSchema,
  userIdParam,
  verifyAgentSchema,
} from './admin.validation';

const router = Router();

// All admin routes require an authenticated ADMIN.
router.use(requireAuth, requireAdmin);

router.get('/dashboard', controller.dashboard);
router.get('/reports', controller.reports);

// User management
router.get('/users', validate(listUsersSchema), controller.listUsers);
router.get('/users/:id', validate(userIdParam), controller.getUser);
router.patch('/users/:id', validate(updateUserSchema), controller.updateUser);

// Agent verification
router.get('/agents', controller.listAgents);
router.patch('/agents/:id/verify', validate(verifyAgentSchema), controller.verifyAgent);

// Property approval system
router.get('/properties', validate(listPropertiesSchema), controller.listProperties);
router.patch('/properties/:id/moderate', validate(moderatePropertySchema), controller.moderateProperty);

// Push notification control
router.post('/broadcast', validate(broadcastSchema), controller.broadcast);

export default router;
