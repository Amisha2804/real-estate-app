import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import * as controller from './savings.controller';
import {
  createGoalSchema,
  depositSchema,
  idParam,
  updateGoalSchema,
  withdrawSchema,
} from './savings.validation';

const router = Router();

router.use(requireAuth);

router.get('/summary', controller.summary);
router.get('/goals', controller.listGoals);
router.post('/goals', validate(createGoalSchema), controller.createGoal);
router.get('/goals/:id', validate(idParam), controller.getGoal);
router.patch('/goals/:id', validate(updateGoalSchema), controller.updateGoal);
router.delete('/goals/:id', validate(idParam), controller.deleteGoal);
router.post('/goals/:id/deposit', validate(depositSchema), controller.deposit);
router.post('/goals/:id/withdraw', validate(withdrawSchema), controller.withdraw);

export default router;
