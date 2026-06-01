import { env } from './env';

type Level = 'debug' | 'info' | 'warn' | 'error';

const COLORS: Record<Level, string> = {
  debug: '\x1b[90m',
  info: '\x1b[36m',
  warn: '\x1b[33m',
  error: '\x1b[31m',
};
const RESET = '\x1b[0m';

function log(level: Level, message: unknown, ...meta: unknown[]) {
  const ts = new Date().toISOString();
  const color = env.isDev ? COLORS[level] : '';
  const reset = env.isDev ? RESET : '';
  const prefix = `${color}[${ts}] ${level.toUpperCase()}${reset}`;
  // eslint-disable-next-line no-console
  const fn = level === 'error' ? console.error : level === 'warn' ? console.warn : console.log;
  fn(prefix, message, ...meta);
}

export const logger = {
  debug: (msg: unknown, ...meta: unknown[]) => env.isDev && log('debug', msg, ...meta),
  info: (msg: unknown, ...meta: unknown[]) => log('info', msg, ...meta),
  warn: (msg: unknown, ...meta: unknown[]) => log('warn', msg, ...meta),
  error: (msg: unknown, ...meta: unknown[]) => log('error', msg, ...meta),
};
