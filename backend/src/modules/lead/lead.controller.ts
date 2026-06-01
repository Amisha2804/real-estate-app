import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import * as service from './lead.service';

export const create = asyncHandler(async (req, res) => {
  const lead = await service.createLead({ ...req.body, userId: req.user?.id });
  return sendCreated(res, lead, 'Your enquiry has been sent');
});

export const listMine = asyncHandler(async (req, res) => {
  const { items, meta } = await service.listAgentLeads(req.user!.id, req.query as never);
  return sendSuccess(res, items, 'Leads', 200, meta);
});

export const updateStatus = asyncHandler(async (req, res) => {
  const lead = await service.updateLeadStatus(req.params.id, req.user!.id, req.body.status);
  return sendSuccess(res, lead, 'Lead updated');
});
