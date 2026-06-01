import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import * as controller from './chat.controller';
import {
  conversationIdSchema,
  sendMessageSchema,
  startConversationSchema,
} from './chat.validation';

const router = Router();

router.use(requireAuth);

router.get('/conversations', controller.listConversations);
router.post('/conversations', validate(startConversationSchema), controller.start);
router.get('/conversations/:id/messages', validate(conversationIdSchema), controller.getMessages);
router.post('/conversations/:id/messages', validate(sendMessageSchema), controller.sendMessage);
router.post('/conversations/:id/read', validate(conversationIdSchema), controller.markRead);

export default router;
