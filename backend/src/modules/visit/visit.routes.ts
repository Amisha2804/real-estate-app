import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import * as controller from './visit.controller';
import { scheduleVisitSchema, updateVisitSchema } from './visit.validation';

const router = Router();

router.use(requireAuth);

router.get('/', controller.list);
router.post('/', validate(scheduleVisitSchema), controller.schedule);
router.patch('/:id', validate(updateVisitSchema), controller.update);

export default router;
