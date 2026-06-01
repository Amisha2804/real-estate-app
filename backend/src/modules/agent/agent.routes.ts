import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { requireAgent } from '../../middleware/roles';
import { asyncHandler } from '../../utils/asyncHandler';
import { sendSuccess } from '../../utils/ApiResponse';
import { getAnalytics } from './agent.service';

const router = Router();

router.get(
  '/analytics',
  requireAuth,
  requireAgent,
  asyncHandler(async (req, res) => {
    const data = await getAnalytics(req.user!.id);
    return sendSuccess(res, data, 'Agent analytics');
  }),
);

export default router;
