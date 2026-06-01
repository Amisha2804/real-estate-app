import { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated, sendSuccess } from '../../utils/ApiResponse';
import { ApiError } from '../../utils/ApiError';
import { env } from '../../config/env';
import { AuthTokens } from './auth.service';
import * as authService from './auth.service';

function ctxFrom(req: Request) {
  return { userAgent: req.get('user-agent') ?? undefined, ip: req.ip };
}

function setAuthCookies(res: Response, tokens: AuthTokens) {
  const common = {
    httpOnly: true,
    secure: env.isProd,
    sameSite: 'lax' as const,
  };
  res.cookie('accessToken', tokens.accessToken, { ...common, maxAge: 15 * 60 * 1000 });
  res.cookie('refreshToken', tokens.refreshToken, {
    ...common,
    maxAge: 30 * 24 * 60 * 60 * 1000,
    path: '/',
  });
}

export const register = asyncHandler(async (req, res) => {
  const result = await authService.register({ ...req.body, ctx: ctxFrom(req) });
  setAuthCookies(res, result.tokens);
  return sendCreated(res, result, 'Account created successfully');
});

export const login = asyncHandler(async (req, res) => {
  const result = await authService.login({ ...req.body, ctx: ctxFrom(req) });
  setAuthCookies(res, result.tokens);
  return sendSuccess(res, result, 'Logged in successfully');
});

export const sendOtp = asyncHandler(async (req, res) => {
  const result = await authService.sendOtp(req.body);
  return sendSuccess(res, result, 'OTP sent');
});

export const verifyOtp = asyncHandler(async (req, res) => {
  const result = await authService.verifyOtp({ ...req.body, ctx: ctxFrom(req) });
  setAuthCookies(res, result.tokens);
  return sendSuccess(res, result, 'OTP verified');
});

export const refresh = asyncHandler(async (req, res) => {
  const raw =
    req.body?.refreshToken ||
    (req as Request & { cookies?: Record<string, string> }).cookies?.refreshToken;
  if (!raw) throw ApiError.unauthorized('Refresh token required');
  const tokens = await authService.refresh(raw, ctxFrom(req));
  setAuthCookies(res, tokens);
  return sendSuccess(res, { tokens }, 'Token refreshed');
});

export const logout = asyncHandler(async (req, res) => {
  const raw =
    req.body?.refreshToken ||
    (req as Request & { cookies?: Record<string, string> }).cookies?.refreshToken;
  await authService.logout(raw);
  res.clearCookie('accessToken');
  res.clearCookie('refreshToken');
  return sendSuccess(res, null, 'Logged out');
});

export const me = asyncHandler(async (req, res) => {
  const user = await authService.me(req.user!.id);
  return sendSuccess(res, user, 'Current user');
});
