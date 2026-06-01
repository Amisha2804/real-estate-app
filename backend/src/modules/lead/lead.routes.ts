import { Router } from 'express';
import { optionalAuth, requireAuth } from '../../middleware/auth';
import { requireAgent } from '../../middleware/roles';
import { validate } from '../../middleware/validate';
import * as controller from './lead.controller';
import { createLeadSchema, listLeadSchema, updateLeadSchema } from './lead.validation';

const router = Router();

// Anyone (logged-in or guest) can submit an enquiry / contact a broker.
router.post('/', optionalAuth, validate(createLeadSchema), controller.create);

// Agent lead pipeline
router.get('/mine', requireAuth, requireAgent, validate(listLeadSchema), controller.listMine);
router.patch('/:id', requireAuth, requireAgent, validate(updateLeadSchema), controller.updateStatus);

export default router;
