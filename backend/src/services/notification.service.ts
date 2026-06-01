import { NotificationType, Prisma } from '@prisma/client';
import { prisma } from '../config/prisma';
import { getFirebaseApp, admin } from '../config/firebase';
import { logger } from '../config/logger';

interface CreateNotificationInput {
  userId: string;
  type?: NotificationType;
  title: string;
  body: string;
  data?: Record<string, string>;
  /** When true, also attempt an FCM push to the user's registered devices. */
  push?: boolean;
}

/**
 * Persist an in-app notification and optionally deliver an FCM push.
 * Push failures never throw — they are logged and swallowed.
 */
export async function createNotification(input: CreateNotificationInput) {
  const notification = await prisma.notification.create({
    data: {
      userId: input.userId,
      type: input.type ?? NotificationType.SYSTEM,
      title: input.title,
      body: input.body,
      data: (input.data ?? undefined) as Prisma.InputJsonValue | undefined,
    },
  });

  if (input.push) {
    await sendPushToUser(input.userId, input.title, input.body, input.data).catch((err) =>
      logger.warn('Push notification failed:', (err as Error).message),
    );
  }

  return notification;
}

/** Send an FCM push to every device token registered for a user. */
export async function sendPushToUser(
  userId: string,
  title: string,
  body: string,
  data?: Record<string, string>,
): Promise<void> {
  const app = getFirebaseApp();
  if (!app) return; // Firebase not configured — no-op

  const tokens = await prisma.fcmToken.findMany({
    where: { userId },
    select: { token: true },
  });
  if (tokens.length === 0) return;

  const message: admin.messaging.MulticastMessage = {
    tokens: tokens.map((t) => t.token),
    notification: { title, body },
    data: data ?? {},
    android: { priority: 'high' },
  };

  const response = await admin.messaging(app).sendEachForMulticast(message);

  // Prune tokens that are no longer valid.
  const invalid: string[] = [];
  response.responses.forEach((r, i) => {
    if (!r.success) {
      const code = r.error?.code;
      if (
        code === 'messaging/invalid-registration-token' ||
        code === 'messaging/registration-token-not-registered'
      ) {
        invalid.push(tokens[i].token);
      }
    }
  });
  if (invalid.length) {
    await prisma.fcmToken.deleteMany({ where: { token: { in: invalid } } });
  }
}

/** Broadcast a push + notification to many users (e.g. admin promo). */
export async function broadcastNotification(
  userIds: string[],
  type: NotificationType,
  title: string,
  body: string,
  data?: Record<string, string>,
) {
  await prisma.notification.createMany({
    data: userIds.map((userId) => ({ userId, type, title, body })),
  });
  await Promise.allSettled(
    userIds.map((userId) => sendPushToUser(userId, title, body, data)),
  );
}
