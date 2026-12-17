import { DomainError } from './money.js';

export const SHOP_TIMEZONE = 'Asia/Kolkata';
export const IST_OFFSET_MS = 19_800_000; // +05:30

const DAY_RE = /^(\d{4})-(\d{2})-(\d{2})$/;

export function parseBusinessDayParts(dayStr) {
  if (typeof dayStr !== 'string') {
    throw new DomainError('VALIDATION_ERROR', 'Business day must be a string.');
  }
  const m = DAY_RE.exec(dayStr);
  if (!m) {
    throw new DomainError('VALIDATION_ERROR', 'Business day must be YYYY-MM-DD.');
  }
  const year = Number.parseInt(m[1], 10);
  const month = Number.parseInt(m[2], 10);
  const day = Number.parseInt(m[3], 10);
  if (month < 1 || month > 12 || day < 1 || day > 31) {
    throw new DomainError('VALIDATION_ERROR', 'Invalid calendar date.');
  }
  const dt = new Date(Date.UTC(year, month - 1, day));
  if (
    dt.getUTCFullYear() !== year ||
    dt.getUTCMonth() !== month - 1 ||
    dt.getUTCDate() !== day
  ) {
    throw new DomainError('VALIDATION_ERROR', 'Non-existent calendar date.');
  }
  return { year, month, day, utcMidnightMs: dt.getTime() };
}

export function validateBusinessDay(dayStr, maxShopDayStr) {
  parseBusinessDayParts(dayStr);
  if (maxShopDayStr) {
    parseBusinessDayParts(maxShopDayStr);
    if (dayStr > maxShopDayStr) {
      throw new DomainError('FUTURE_BUSINESS_DAY', 'Future business day is not allowed.');
    }
  }
  return dayStr;
}

export function toShopDay(utcDate = new Date()) {
  const ms = utcDate instanceof Date ? utcDate.getTime() : Number(utcDate);
  const ist = new Date(ms + IST_OFFSET_MS);
  const y = ist.getUTCFullYear().toString().padStart(4, '0');
  const m = (ist.getUTCMonth() + 1).toString().padStart(2, '0');
  const d = ist.getUTCDate().toString().padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function daysBetween(fromDayStr, toDayStr) {
  const a = parseBusinessDayParts(fromDayStr);
  const b = parseBusinessDayParts(toDayStr);
  return Math.round((b.utcMidnightMs - a.utcMidnightMs) / 86_400_000);
}

export function addCalendarDays(dayStr, deltaDays) {
  const { year, month, day } = parseBusinessDayParts(dayStr);
  const dt = new Date(Date.UTC(year, month - 1, day + deltaDays));
  const y = dt.getUTCFullYear().toString().padStart(4, '0');
  const m = (dt.getUTCMonth() + 1).toString().padStart(2, '0');
  const d = dt.getUTCDate().toString().padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function shopDayRangeToUtcBounds(fromDayStr, throughDayStr) {
  const from = parseBusinessDayParts(fromDayStr);
  const through = parseBusinessDayParts(throughDayStr);
  if (fromDayStr > throughDayStr) {
    throw new DomainError('VALIDATION_ERROR', 'Start date cannot be after end date.');
  }
  return {
    startInclusiveUtc: new Date(from.utcMidnightMs - IST_OFFSET_MS),
    endExclusiveUtc: new Date(through.utcMidnightMs + 86_400_000 - IST_OFFSET_MS),
  };
}

export function monthStartForDay(dayStr) {
  const { year, month } = parseBusinessDayParts(dayStr);
  return `${year.toString().padStart(4, '0')}-${month.toString().padStart(2, '0')}-01`;
}
