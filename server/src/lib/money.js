export const MAX_ENTRY_PAISE = 90_000_000_000_000n; // ₹90,000 crore
export const MAX_TOTAL_PAISE = 900_000_000_000_000_000n; // Safe within signed BSON Int64

export class DomainError extends Error {
  constructor(code, message, details = null) {
    super(message);
    this.name = 'DomainError';
    this.code = code;
    this.details = details;
  }
}

export function normalizeDevanagariDigits(input) {
  let out = '';
  for (let i = 0; i < input.length; i += 1) {
    const code = input.charCodeAt(i);
    if (code >= 0x0966 && code <= 0x096f) {
      out += String.fromCharCode(0x30 + (code - 0x0966));
    } else {
      out += input[i];
    }
  }
  return out;
}

const WESTERN_GROUP_RE = /^\d{1,3}(,\d{3})+$/;
const INDIAN_GROUP_RE = /^\d{1,2}(,\d{2})*,\d{3}$/;
const PLAIN_INT_RE = /^\d+$/;
const FRAC_RE = /^\d{1,2}$/;

/**
 * Strictly parses a human-entered rupee string into positive integer paise (BigInt).
 * Never uses floating-point arithmetic.
 */
export function parseRupeesStrict(raw) {
  if (typeof raw !== 'string') {
    throw new DomainError('INVALID_AMOUNT', 'Amount must be a string.');
  }
  const normalized = normalizeDevanagariDigits(raw.trim());
  if (normalized.length === 0) {
    throw new DomainError('INVALID_AMOUNT', 'Amount cannot be empty.');
  }
  if (/^[+-]/.test(normalized) || /[eE\s]/.test(normalized)) {
    throw new DomainError('INVALID_AMOUNT', 'Invalid characters or exponent notation.');
  }

  const parts = normalized.split('.');
  if (parts.length > 2) {
    throw new DomainError('INVALID_AMOUNT', 'Multiple decimal points.');
  }

  const intRaw = parts[0];
  const fracRaw = parts.length === 2 ? parts[1] : '';

  if (parts.length === 2 && fracRaw.length === 0) {
    throw new DomainError('INVALID_AMOUNT', 'Trailing decimal point requires digits.');
  }
  if (intRaw.length === 0) {
    throw new DomainError('INVALID_AMOUNT', 'Missing integer part before decimal.');
  }
  if (parts.length === 2 && !FRAC_RE.test(fracRaw)) {
    throw new DomainError('INVALID_AMOUNT', 'Maximum two decimal places allowed.');
  }

  let intClean;
  if (intRaw.includes(',')) {
    if (!WESTERN_GROUP_RE.test(intRaw) && !INDIAN_GROUP_RE.test(intRaw)) {
      throw new DomainError('INVALID_AMOUNT', 'Malformed digit grouping.');
    }
    intClean = intRaw.replaceAll(',', '');
  } else {
    if (!PLAIN_INT_RE.test(intRaw)) {
      throw new DomainError('INVALID_AMOUNT', 'Invalid digits in amount.');
    }
    intClean = intRaw;
  }

  const fracPadded = fracRaw.padEnd(2, '0');
  const paise = BigInt(intClean + fracPadded);
  if (paise <= 0n || paise > MAX_ENTRY_PAISE) {
    throw new DomainError('INVALID_AMOUNT', 'Amount out of valid positive range.');
  }
  return paise;
}

/**
 * Parses a canonical wire string (e.g. "12300") or safe fixture integer into BigInt paise.
 */
export function parsePaise(raw, { allowZero = false } = {}) {
  let val;
  if (typeof raw === 'bigint') {
    val = raw;
  } else if (typeof raw === 'number') {
    if (!Number.isSafeInteger(raw)) {
      throw new DomainError('INVALID_AMOUNT', 'Unsafe numeric paise.');
    }
    val = BigInt(raw);
  } else if (typeof raw === 'string') {
    if (!/^\d+$/.test(raw)) {
      throw new DomainError('INVALID_AMOUNT', 'Wire paise must be canonical unsigned digits.');
    }
    if (raw.length > 1 && raw.startsWith('0')) {
      throw new DomainError('INVALID_AMOUNT', 'Wire paise cannot have leading zeros.');
    }
    val = BigInt(raw);
  } else {
    throw new DomainError('INVALID_AMOUNT', 'Unsupported paise value.');
  }

  if (allowZero ? val < 0n : val <= 0n) {
    throw new DomainError('INVALID_AMOUNT', 'Paise must be positive.');
  }
  if (val > MAX_TOTAL_PAISE) {
    throw new DomainError('INVALID_AMOUNT', 'Paise exceeds maximum supported bound.');
  }
  return val;
}

export function paiseToWire(paise) {
  if (typeof paise !== 'bigint') {
    throw new TypeError('paiseToWire expects BigInt.');
  }
  return paise.toString(10);
}

export function addCheckedPaise(a, b) {
  const sum = a + b;
  if (sum > MAX_TOTAL_PAISE || sum < -MAX_TOTAL_PAISE) {
    throw new DomainError('INVALID_AMOUNT', 'Checked paise accumulator overflow.');
  }
  return sum;
}

export function formatIndianDigits(intDigitsStr) {
  if (intDigitsStr.length <= 3) return intDigitsStr;
  const lastThree = intDigitsStr.slice(-3);
  let rest = intDigitsStr.slice(0, -3);
  const groups = [];
  while (rest.length > 2) {
    groups.unshift(rest.slice(-2));
    rest = rest.slice(0, -2);
  }
  if (rest.length > 0) {
    groups.unshift(rest);
  }
  return `${groups.join(',')},${lastThree}`;
}

export function formatPaiseInr(paise, { withSymbol = true } = {}) {
  const neg = paise < 0n;
  const abs = neg ? -paise : paise;
  const rupees = abs / 100n;
  const rem = abs % 100n;
  const grouped = formatIndianDigits(rupees.toString(10));
  const frac = rem === 0n ? '' : `.${rem.toString(10).padStart(2, '0')}`;
  const prefix = `${neg ? '-' : ''}${withSymbol ? '₹' : ''}`;
  return `${prefix}${grouped}${frac}`;
}
