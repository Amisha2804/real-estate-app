import path from 'path';
import express, { Application, Request, Response } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import compression from 'compression';
import morgan from 'morgan';
import cookieParser from 'cookie-parser';
import { env } from './config/env';
import { globalLimiter } from './middleware/rateLimiter';
import { errorHandler, notFoundHandler } from './middleware/error';
import apiRoutes from './routes';

export function createApp(): Application {
  const app = express();

  app.set('trust proxy', 1);

  // Security & parsing
  app.use(
    helmet({
      crossOriginResourcePolicy: { policy: 'cross-origin' }, // allow images to load cross-origin
    }),
  );
  app.use(
    cors({
      origin: env.corsOrigins === '*' ? true : env.corsOrigins,
      credentials: true,
    }),
  );
  app.use(express.json({ limit: '2mb' }));
  app.use(express.urlencoded({ extended: true }));
  app.use(cookieParser());
  app.use(compression());

  if (!env.isProd) app.use(morgan('dev'));
  else app.use(morgan('combined'));

  // Static uploads
  app.use(
    `/${env.UPLOAD_DIR}`,
    express.static(path.resolve(process.cwd(), env.UPLOAD_DIR)),
  );

  // Health check
  app.get('/health', (_req: Request, res: Response) => {
    res.json({ success: true, status: 'ok', uptime: process.uptime(), env: env.NODE_ENV });
  });

  // API (rate-limited)
  app.use(env.API_PREFIX, globalLimiter, apiRoutes);

  // 404 + error handling (must be last)
  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
