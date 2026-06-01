import { PropertyStatus } from '@prisma/client';
import { asyncHandler } from '../../utils/asyncHandler';
import { sendSuccess } from '../../utils/ApiResponse';
import * as service from './admin.service';
import { setStatus as setPropertyStatus } from '../property/property.service';

export const dashboard = asyncHandler(async (_req, res) => {
  const data = await service.getDashboard();
  return sendSuccess(res, data, 'Admin dashboard');
});

export const listUsers = asyncHandler(async (req, res) => {
  const { items, meta } = await service.listUsers(req.query as never);
  return sendSuccess(res, items, 'Users', 200, meta);
});

export const getUser = asyncHandler(async (req, res) => {
  const user = await service.getUser(req.params.id);
  return sendSuccess(res, user, 'User');
});

export const updateUser = asyncHandler(async (req, res) => {
  const user = await service.updateUser(req.params.id, req.body);
  return sendSuccess(res, user, 'User updated');
});

export const listAgents = asyncHandler(async (req, res) => {
  const verified =
    req.query.verified === undefined ? undefined : req.query.verified === 'true';
  const { items, meta } = await service.listAgents({ ...req.query, verified } as never);
  return sendSuccess(res, items, 'Agents', 200, meta);
});

export const verifyAgent = asyncHandler(async (req, res) => {
  const profile = await service.verifyAgent(req.params.id, req.user!.id, req.body.isVerified);
  return sendSuccess(res, profile, 'Agent verification updated');
});

export const listProperties = asyncHandler(async (req, res) => {
  const { items, meta } = await service.listProperties(req.query as never);
  return sendSuccess(res, items, 'Properties', 200, meta);
});

export const moderateProperty = asyncHandler(async (req, res) => {
  const property = await setPropertyStatus(
    req.params.id,
    req.user!.id,
    req.body.status as PropertyStatus,
    req.body.rejectionReason,
  );
  return sendSuccess(res, property, 'Property moderated');
});

export const reports = asyncHandler(async (_req, res) => {
  const data = await service.getReports();
  return sendSuccess(res, data, 'Reports');
});

export const broadcast = asyncHandler(async (req, res) => {
  const result = await service.broadcast(req.body);
  return sendSuccess(res, result, 'Notification broadcast queued');
});
