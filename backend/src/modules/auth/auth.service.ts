import { OtpPurpose, Prisma, Role, User } from '@prisma/client';
import { prisma } from '../../config/prisma';
import { env } from '../../config/env';
import { logger } from '../../config/logger';
import { ApiError } from '../../utils/ApiError';
import {
  comparePassword,
  generateOtpCode,
  hashPassword,
  randomId,
  sha256,
} from '../../utils/crypto';
import { signAccessToken, signRefreshToken, verifyRefreshToken } from '../../utils/jwt';
import { expiryFromNow } from '../../utils/duration';
import { publicUserSelect } from '../user/user.select';

interface TokenContext {
  userAgent?: string;
  ip?: string;
}

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

/** Issue an access token + a rotating, persisted refresh token. */
export async function issueTokens(user: Pick<User, 'id' | 'role'>, ctx: TokenContext = {}): Promise<AuthTokens> {
  const accessToken = signAccessToken(user.id, user.role);

  const jti = randomId(16);
  const refreshToken = signRefreshToken(user.id, jti);

  await prisma.refreshToken.create({
    data: {
      userId: user.id,
      tokenHash: sha256(refreshToken),
      expiresAt: expiryFromNow(env.JWT_REFRESH_EXPIRES_IN),
      userAgent: ctx.userAgent,
      ip: ctx.ip,
    },
  });

  return { accessToken, refreshToken };
}

async function getPublicUser(userId: string) {
  return prisma.user.findUnique({ where: { id: userId }, select: publicUserSelect });
}

export async function register(input: {
  fullName: string;
  phone: string;
  email?: string;
  password: string;
  role?: Role;
  ctx?: TokenContext;
}) {
  const existing = await prisma.user.findFirst({
    where: { OR: [{ phone: input.phone }, ...(input.email ? [{ email: input.email }] : [])] },
    select: { id: true },
  });
  if (existing) throw ApiError.conflict('An account with this phone or email already exists');

  const passwordHash = await hashPassword(input.password);
  const role = input.role === Role.AGENT ? Role.AGENT : Role.USER;

  const user = await prisma.user.create({
    data: {
      fullName: input.fullName,
      phone: input.phone,
      email: input.email,
      passwordHash,
      role,
      // Agents get an (unverified) profile shell on signup.
      ...(role === Role.AGENT ? { agentProfile: { create: {} } } : {}),
    },
  });

  const tokens = await issueTokens(user, input.ctx);
  return { user: await getPublicUser(user.id), tokens };
}

export async function login(input: {
  phone?: string;
  email?: string;
  password: string;
  ctx?: TokenContext;
}) {
  const where: Prisma.UserWhereInput = input.phone
    ? { phone: input.phone }
    : { email: input.email };

  const user = await prisma.user.findFirst({ where });
  if (!user || !user.passwordHash) {
    throw ApiError.unauthorized('Invalid credentials');
  }
  const ok = await comparePassword(input.password, user.passwordHash);
  if (!ok) throw ApiError.unauthorized('Invalid credentials');
  if (!user.isActive) throw ApiError.forbidden('Account is disabled');

  await prisma.user.update({ where: { id: user.id }, data: { lastLoginAt: new Date() } });
  const tokens = await issueTokens(user, input.ctx);
  return { user: await getPublicUser(user.id), tokens };
}

/** Create & store a hashed OTP. Returns the plain code only in dev mode. */
export async function sendOtp(input: { phone: string; purpose: OtpPurpose }) {
  const code = generateOtpCode();

  // Invalidate any previous unconsumed OTPs for this identifier/purpose.
  await prisma.otp.deleteMany({
    where: { identifier: input.phone, purpose: input.purpose, consumedAt: null },
  });

  await prisma.otp.create({
    data: {
      identifier: input.phone,
      codeHash: sha256(code),
      purpose: input.purpose,
      expiresAt: new Date(Date.now() + env.OTP_EXP_MINUTES * 60 * 1000),
    },
  });

  if (env.OTP_DEV_MODE) {
    logger.info(`📲 OTP for ${input.phone} (${input.purpose}): ${code}`);
  } else {
    // TODO: integrate an SMS provider (Twilio, MSG91, AWS SNS, Firebase Phone Auth).
    logger.info(`Dispatch OTP to ${input.phone} via SMS provider`);
  }

  return {
    expiresInMinutes: env.OTP_EXP_MINUTES,
    ...(env.OTP_DEV_MODE ? { devCode: code } : {}),
  };
}

const MAX_OTP_ATTEMPTS = 5;

export async function verifyOtp(input: {
  phone: string;
  code: string;
  purpose: OtpPurpose;
  fullName?: string;
  ctx?: TokenContext;
}) {
  const otp = await prisma.otp.findFirst({
    where: { identifier: input.phone, purpose: input.purpose, consumedAt: null },
    orderBy: { createdAt: 'desc' },
  });
  if (!otp) throw ApiError.badRequest('No active OTP found. Please request a new one.');
  if (otp.expiresAt < new Date()) throw ApiError.badRequest('OTP has expired');
  if (otp.attempts >= MAX_OTP_ATTEMPTS) {
    throw ApiError.tooMany('Too many incorrect attempts. Request a new OTP.');
  }

  if (otp.codeHash !== sha256(input.code)) {
    await prisma.otp.update({ where: { id: otp.id }, data: { attempts: { increment: 1 } } });
    throw ApiError.badRequest('Incorrect OTP');
  }

  await prisma.otp.update({ where: { id: otp.id }, data: { consumedAt: new Date() } });

  // For LOGIN / SIGNUP, find or create the user and issue tokens.
  let user = await prisma.user.findUnique({ where: { phone: input.phone } });
  if (!user) {
    user = await prisma.user.create({
      data: {
        phone: input.phone,
        fullName: input.fullName?.trim() || 'New User',
        isPhoneVerified: true,
        role: Role.USER,
      },
    });
  } else {
    user = await prisma.user.update({
      where: { id: user.id },
      data: { isPhoneVerified: true, lastLoginAt: new Date() },
    });
  }

  const tokens = await issueTokens(user, input.ctx);
  return { user: await getPublicUser(user.id), tokens };
}

/** Rotate a refresh token: validate, revoke the old one, issue a new pair. */
export async function refresh(rawToken: string, ctx: TokenContext = {}): Promise<AuthTokens> {
  let payload;
  try {
    payload = verifyRefreshToken(rawToken);
  } catch {
    throw ApiError.unauthorized('Invalid refresh token');
  }

  const stored = await prisma.refreshToken.findUnique({
    where: { tokenHash: sha256(rawToken) },
  });
  if (!stored || stored.revokedAt || stored.expiresAt < new Date()) {
    throw ApiError.unauthorized('Refresh token expired or revoked');
  }

  const user = await prisma.user.findUnique({
    where: { id: payload.sub },
    select: { id: true, role: true, isActive: true },
  });
  if (!user || !user.isActive) throw ApiError.unauthorized('User unavailable');

  // Revoke the used token (rotation) then issue a fresh pair.
  await prisma.refreshToken.update({
    where: { id: stored.id },
    data: { revokedAt: new Date() },
  });
  return issueTokens(user, ctx);
}

export async function logout(rawToken?: string) {
  if (!rawToken) return;
  await prisma.refreshToken.updateMany({
    where: { tokenHash: sha256(rawToken), revokedAt: null },
    data: { revokedAt: new Date() },
  });
}

export async function me(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: {
      ...publicUserSelect,
      agentProfile: {
        select: {
          agencyName: true,
          licenseNumber: true,
          experienceYears: true,
          about: true,
          city: true,
          isVerified: true,
          ratingAvg: true,
          ratingCount: true,
        },
      },
    },
  });
  if (!user) throw ApiError.notFound('User not found');
  return user;
}
