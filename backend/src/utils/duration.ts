/**
 * Parse a short duration string ("15m", "30d", "12h", "45s", "2w")
 * into milliseconds. Defaults to treating a bare number as seconds.
 */
export function parseDurationMs(input: string): number {
  const match = /^(\d+)\s*(s|m|h|d|w)?$/.exec(input.trim());
  if (!match) throw new Error(`Invalid duration: ${input}`);
  const value = Number(match[1]);
  const unit = match[2] ?? 's';
  const multipliers: Record<string, number> = {
    s: 1000,
    m: 60 * 1000,
    h: 60 * 60 * 1000,
    d: 24 * 60 * 60 * 1000,
    w: 7 * 24 * 60 * 60 * 1000,
  };
  return value * multipliers[unit];
}

export function expiryFromNow(duration: string): Date {
  return new Date(Date.now() + parseDurationMs(duration));
}
