import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import * as controller from './notification.controller';

const router = Router();

router.use(requireAuth);

router.get('/', controller.list);
router.get('/unread-count', controller.unreadCount);
router.post('/:id/read', controller.markRead);
router.post('/read-all', controller.markAllRead);

export default router;
