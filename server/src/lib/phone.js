import { parsePhoneNumberFromString } from 'libphonenumber-js';
import crypto from 'node:crypto';
import { DomainError } from '../lib/money.js';

export function normalizeIndianMobile(raw) {
  if (typeof raw !== 'string' || raw.trim().length === 0) {
    throw new DomainError('VALIDATION_ERROR', 'Phone number is required.');
  }
  const parsed = parsePhoneNumberFromString(raw.trim(), 'IN');
  if (!parsed || !parsed.isValid() || parsed.country !== 'IN') {
    throw new DomainError('VALIDATION_ERROR', 'Invalid Indian mobile number.');
  }
  const e164 = parsed.number; // +91XXXXXXXXXX
  const national = parsed.nationalNumber;
  if (!/^[6-9]\d{9}$/.test(national)) {
    throw new DomainError('VALIDATION_ERROR', 'Mobile number must be a valid 10-digit Indian mobile.');
  }
  return e164;
}

export function normalizeOptionalPhone(raw) {
  if (raw === null || raw === undefined || String(raw).trim() === '') {
    return null;
  }
  const parsed = parsePhoneNumberFromString(String(raw).trim(), 'IN');
  if (!parsed || !parsed.isValid()) {
    throw new DomainError('VALIDATION_ERROR', 'Invalid phone number.');
  }
  return parsed.number;
}

export function maskPhone(e164) {
  if (!e164 || e164.length < 4) return '••••';
  const last4 = e164.slice(-4);
  return `+91 ••••••${last4}`;
}

export function hashPhoneForSubject(e164, pepper = 'hisabi-subject-v1') {
  return crypto.createHmac('sha256', pepper).update(e164, 'utf8').digest('hex');
}
