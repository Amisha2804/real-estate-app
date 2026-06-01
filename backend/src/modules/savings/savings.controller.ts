import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import * as service from './savings.service';

export const summary = asyncHandler(async (req, res) => {
  const data = await service.summary(req.user!.id);
  return sendSuccess(res, data, 'Savings summary');
});

export const listGoals = asyncHandler(async (req, res) => {
  const goals = await service.listGoals(req.user!.id);
  return sendSuccess(res, goals, 'Savings goals');
});

export const getGoal = asyncHandler(async (req, res) => {
  const goal = await service.getGoal(req.user!.id, req.params.id);
  return sendSuccess(res, goal, 'Savings goal');
});

export const createGoal = asyncHandler(async (req, res) => {
  const goal = await service.createGoal(req.user!.id, req.body);
  return sendCreated(res, goal, 'Goal created');
});

export const updateGoal = asyncHandler(async (req, res) => {
  const goal = await service.updateGoal(req.user!.id, req.params.id, req.body);
  return sendSuccess(res, goal, 'Goal updated');
});

export const deposit = asyncHandler(async (req, res) => {
  const goal = await service.deposit(req.user!.id, req.params.id, req.body.amount, req.body.note);
  return sendSuccess(res, goal, 'Money added');
});

export const withdraw = asyncHandler(async (req, res) => {
  const goal = await service.withdraw(req.user!.id, req.params.id, req.body.amount);
  return sendSuccess(res, goal, 'Money withdrawn');
});

export const deleteGoal = asyncHandler(async (req, res) => {
  const result = await service.deleteGoal(req.user!.id, req.params.id);
  return sendSuccess(res, result, 'Goal deleted');
});
