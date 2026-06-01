import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import * as service from './visit.service';

export const schedule = asyncHandler(async (req, res) => {
  const visit = await service.scheduleVisit({ userId: req.user!.id, ...req.body });
  return sendCreated(res, visit, 'Visit requested');
});

export const list = asyncHandler(async (req, res) => {
  const { items, meta } = await service.listForUser(req.user!.id, req.user!.role, {
    ...req.query,
    as: req.query.as as string | undefined,
  });
  return sendSuccess(res, items, 'Visits', 200, meta);
});

export const update = asyncHandler(async (req, res) => {
  const visit = await service.updateVisit(req.params.id, req.user!, req.body);
  return sendSuccess(res, visit, 'Visit updated');
});
