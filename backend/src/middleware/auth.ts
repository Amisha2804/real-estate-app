import { NextFunction, Request, Response } from 'express';
import { ApiError } from '../utils/ApiError';
import { verifyAccessToken } from '../utils/jwt';
import { prisma } from '../config/prisma';

function extractToken(req: Request): string | null {
  const header = req.headers.authorization;
  if (header && header.startsWith('Bearer ')) {
    return header.slice(7).trim();
  }
  // also accept token in cookie (useful for the web/admin client)
  const cookieToken = (req as Request & { cookies?: Record<string, string> }).cookies
    ?.accessToken;
  return cookieToken ?? null;
}

/** Require a valid access token. Attaches `req.user`. */
export async function requireAuth(req: Request, _res: Response, next: NextFunction) {
  try {
    const token = extractToken(req);
    if (!token) throw ApiError.unauthorized('Authentication token missing');

    const payload = verifyAccessToken(token);
    if (payload.type !== 'access') throw ApiError.unauthorized('Invalid token type');

    const user = await prisma.user.findUnique({
      where: { id: payload.sub },
      select: { id: true, role: true, isActive: true },
    });
    if (!user) throw ApiError.unauthorized('User no longer exists');
    if (!user.isActive) throw ApiError.forbidden('Account is disabled');

    req.user = { id: user.id, role: user.role };
    next();
  } catch (err) {
    if (err instanceof ApiError) return next(err);
    return next(ApiError.unauthorized('Invalid or expired token'));
  }
}

/** Attach `req.user` if a valid token is present, but never reject. */
export async function optionalAuth(req: Request, _res: Response, next: NextFunction) {
  try {
    const token = extractToken(req);
    if (!token) return next();
    const payload = verifyAccessToken(token);
    if (payload.type === 'access') {
      req.user = { id: payload.sub, role: payload.role };
    }
  } catch {
    // ignore — treat as anonymous
  }
  next();
}
