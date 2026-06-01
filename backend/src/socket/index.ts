import { Server as HttpServer } from 'http';
import { Server, Socket } from 'socket.io';
import { env } from '../config/env';
import { logger } from '../config/logger';
import { verifyAccessToken } from '../utils/jwt';
import * as chatService from '../modules/chat/chat.service';

let io: Server | null = null;

/** Room name for a user's personal channel. */
const userRoom = (userId: string) => `user:${userId}`;

export function initSocket(server: HttpServer): Server {
  io = new Server(server, {
    cors: {
      origin: env.corsOrigins === '*' ? '*' : env.corsOrigins,
      credentials: true,
    },
  });

  // Authenticate every socket via JWT (handshake auth or Authorization header).
  io.use((socket, next) => {
    try {
      const token =
        (socket.handshake.auth?.token as string | undefined) ||
        socket.handshake.headers.authorization?.replace('Bearer ', '');
      if (!token) return next(new Error('Authentication required'));
      const payload = verifyAccessToken(token);
      (socket.data as { userId: string }).userId = payload.sub;
      next();
    } catch {
      next(new Error('Invalid token'));
    }
  });

  io.on('connection', (socket: Socket) => {
    const userId = (socket.data as { userId: string }).userId;
    socket.join(userRoom(userId));
    logger.debug(`🔌 Socket connected: ${userId}`);

    // Join a conversation room for typing indicators / read receipts.
    socket.on('conversation:join', (conversationId: string) => {
      socket.join(`conversation:${conversationId}`);
    });

    socket.on('conversation:leave', (conversationId: string) => {
      socket.leave(`conversation:${conversationId}`);
    });

    // Real-time send (alternative to the REST endpoint).
    socket.on(
      'message:send',
      async (
        payload: { conversationId: string; content: string; attachmentUrl?: string },
        ack?: (res: unknown) => void,
      ) => {
        try {
          const { message, recipientId } = await chatService.sendMessage(
            payload.conversationId,
            userId,
            payload.content,
            payload.attachmentUrl,
          );
          io?.to(userRoom(recipientId)).emit('message:new', {
            conversationId: payload.conversationId,
            message,
          });
          socket
            .to(`conversation:${payload.conversationId}`)
            .emit('message:new', { conversationId: payload.conversationId, message });
          ack?.({ success: true, message });
        } catch (err) {
          ack?.({ success: false, error: (err as Error).message });
        }
      },
    );

    socket.on('typing', ({ conversationId }: { conversationId: string }) => {
      socket.to(`conversation:${conversationId}`).emit('typing', { conversationId, userId });
    });

    socket.on('disconnect', () => {
      logger.debug(`🔌 Socket disconnected: ${userId}`);
    });
  });

  logger.info('💬 Socket.io initialised');
  return io;
}

/** Push an event to a specific user's room (used by REST controllers). */
export function emitToUser(userId: string, event: string, data: unknown): void {
  io?.to(userRoom(userId)).emit(event, data);
}

export function getIo(): Server | null {
  return io;
}
