import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import { emitToUser } from '../../socket';
import * as service from './chat.service';

export const start = asyncHandler(async (req, res) => {
  const convo = await service.getOrCreateConversation(
    req.user!.id,
    req.body.targetUserId,
    req.body.propertyId,
  );
  return sendCreated(res, convo, 'Conversation ready');
});

export const listConversations = asyncHandler(async (req, res) => {
  const { items, meta } = await service.listConversations(req.user!.id, req.query);
  return sendSuccess(res, items, 'Conversations', 200, meta);
});

export const getMessages = asyncHandler(async (req, res) => {
  const { items, meta } = await service.getMessages(req.params.id, req.user!.id, req.query);
  return sendSuccess(res, items, 'Messages', 200, meta);
});

export const sendMessage = asyncHandler(async (req, res) => {
  const { message, recipientId } = await service.sendMessage(
    req.params.id,
    req.user!.id,
    req.body.content,
    req.body.attachmentUrl,
  );
  // Deliver in real time if the recipient has an open socket.
  emitToUser(recipientId, 'message:new', { conversationId: req.params.id, message });
  return sendCreated(res, message, 'Message sent');
});

export const markRead = asyncHandler(async (req, res) => {
  const result = await service.markRead(req.params.id, req.user!.id);
  return sendSuccess(res, result, 'Marked as read');
});
