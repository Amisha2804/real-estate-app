import { Router } from 'express';
import authRoutes from '../modules/auth/auth.routes';
import userRoutes from '../modules/user/user.routes';
import propertyRoutes from '../modules/property/property.routes';
import categoryRoutes from '../modules/category/category.routes';
import visitRoutes from '../modules/visit/visit.routes';
import leadRoutes from '../modules/lead/lead.routes';
import chatRoutes from '../modules/chat/chat.routes';
import agentRoutes from '../modules/agent/agent.routes';
import subscriptionRoutes from '../modules/subscription/subscription.routes';
import bannerRoutes from '../modules/banner/banner.routes';
import notificationRoutes from '../modules/notification/notification.routes';
import adminRoutes from '../modules/admin/admin.routes';
import toolsRoutes from '../modules/tools/tools.routes';
import uploadRoutes from '../modules/upload/upload.routes';
import savingsRoutes from '../modules/savings/savings.routes';

const router = Router();

router.get('/', (_req, res) => {
  res.json({
    success: true,
    message: 'EstateHub API',
    version: '1.0.0',
    docs: '/api/v1/docs (see API.md)',
  });
});

router.use('/auth', authRoutes);
router.use('/users', userRoutes);
router.use('/properties', propertyRoutes);
router.use('/categories', categoryRoutes);
router.use('/visits', visitRoutes);
router.use('/leads', leadRoutes);
router.use('/chat', chatRoutes);
router.use('/agents', agentRoutes);
router.use('/subscriptions', subscriptionRoutes);
router.use('/banners', bannerRoutes);
router.use('/notifications', notificationRoutes);
router.use('/admin', adminRoutes);
router.use('/tools', toolsRoutes);
router.use('/upload', uploadRoutes);
router.use('/savings', savingsRoutes);

export default router;
