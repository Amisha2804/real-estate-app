import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import * as service from './subscription.service';

export const listPlans = asyncHandler(async (req, res) => {
  const includeInactive = req.user?.role === 'ADMIN' && req.query.all === 'true';
  const plans = await service.listPlans({ includeInactive });
  return sendSuccess(res, plans, 'Subscription plans');
});

export const createPlan = asyncHandler(async (req, res) => {
  const plan = await service.createPlan(req.body);
  return sendCreated(res, plan, 'Plan created');
});

export const updatePlan = asyncHandler(async (req, res) => {
  const plan = await service.updatePlan(req.params.id, req.body);
  return sendSuccess(res, plan, 'Plan updated');
});

export const deletePlan = asyncHandler(async (req, res) => {
  const result = await service.deletePlan(req.params.id);
  return sendSuccess(res, result, 'Plan archived');
});

export const subscribe = asyncHandler(async (req, res) => {
  const sub = await service.subscribe(req.user!.id, req.body.planId, req.body.autoRenew);
  return sendCreated(res, sub, 'Subscribed successfully');
});

export const mySubscription = asyncHandler(async (req, res) => {
  const sub = await service.getMySubscription(req.user!.id);
  return sendSuccess(res, sub, 'Current subscription');
});

export const cancel = asyncHandler(async (req, res) => {
  const sub = await service.cancel(req.user!.id, req.params.id);
  return sendSuccess(res, sub, 'Subscription cancelled');
});
