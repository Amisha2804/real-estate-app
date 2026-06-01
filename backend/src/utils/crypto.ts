import bcrypt from 'bcryptjs';
import crypto from 'crypto';
import { env } from '../config/env';

const SALT_ROUNDS = 10;

export async function hashPassword(plain: string): Promise<string> {
  return bcrypt.hash(plain, SALT_ROUNDS);
}

export async function comparePassword(plain: string, hash: string): Promise<boolean> {
  return bcrypt.compare(plain, hash);
}

/** Generate a numeric OTP code of OTP_LENGTH digits. */
export function generateOtpCode(): string {
  const length = env.OTP_LENGTH;
  const max = 10 ** length;
  const code = crypto.randomInt(0, max).toString().padStart(length, '0');
  return code;
}

/** Hash OTP codes / refresh tokens before persisting them. */
export function sha256(value: string): string {
  return crypto.createHash('sha256').update(value).digest('hex');
}

export function randomId(bytes = 24): string {
  return crypto.randomBytes(bytes).toString('hex');
}
