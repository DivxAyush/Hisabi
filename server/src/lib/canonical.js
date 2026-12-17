import crypto from 'node:crypto';

export function canonicalizeValue(value) {
  if (value === null || value === undefined) {
    return undefined;
  }
  if (typeof value === 'bigint') {
    return value.toString(10);
  }
  if (value instanceof Date) {
    return value.toISOString();
  }
  if (Array.isArray(value)) {
    return value.map((item) => {
      const c = canonicalizeValue(item);
      return c === undefined ? null : c;
    });
  }
  if (typeof value === 'object') {
    const out = {};
    const keys = Object.keys(value).sort((a, b) => (a < b ? -1 : a > b ? 1 : 0));
    for (const k of keys) {
      const c = canonicalizeValue(value[k]);
      if (c !== undefined) {
        out[k] = c;
      }
    }
    return out;
  }
  return value;
}

export function canonicalJson(value) {
  return JSON.stringify(canonicalizeValue(value));
}

export function sha256Canonical(value) {
  return crypto.createHash('sha256').update(canonicalJson(value), 'utf8').digest('hex');
}

export function buildOperationHashInput({
  shopId,
  opId,
  writerGeneration,
  localSeq,
  type,
  schemaVersion = 1,
  baseCustomerVersion = 0,
  recordedAt,
  body,
}) {
  return {
    baseCustomerVersion,
    body,
    localSeq,
    opId,
    recordedAt: recordedAt instanceof Date ? recordedAt.toISOString() : new Date(recordedAt).toISOString(),
    schemaVersion,
    shopId,
    type,
    writerGeneration,
  };
}

export function computeOperationHash(op) {
  return sha256Canonical(buildOperationHashInput(op));
}

export function makePostingSlot(writerGeneration, localSeq, ordinal, entryId) {
  const gen = String(writerGeneration).padStart(6, '0');
  const seq = String(localSeq).padStart(10, '0');
  const ord = String(ordinal).padStart(4, '0');
  return `${gen}:${seq}:${ord}:${entryId}`;
}
