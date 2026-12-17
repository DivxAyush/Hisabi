import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { ZodError } from 'zod';
import { DomainError } from '../lib/money.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const reasonCodesPath = path.resolve(__dirname, '../../../contracts/reason_codes.json');
const reasonMeta = JSON.parse(fs.readFileSync(reasonCodesPath, 'utf8')).codes;

export function requestIdMiddleware(req, res, next) {
  const id = req.headers['x-request-id'];
  req.requestId = typeof id === 'string' && /^[a-zA-Z0-9_-]{8,64}$/.test(id)
    ? id
    : crypto.randomUUID();
  res.setHeader('X-Request-Id', req.requestId);
  next();
}

export function httpError(code, safeMessage, details = null) {
  const err = new DomainError(code, safeMessage, details);
  return err;
}

export function errorHandler(err, req, res, _next) {
  const traceId = req.requestId || crypto.randomUUID();

  if (err instanceof ZodError) {
    const meta = reasonMeta.VALIDATION_ERROR;
    return res.status(meta.httpStatus).json({
      error: {
        code: 'VALIDATION_ERROR',
        messageKey: meta.messageKey,
        retryable: meta.retryable,
        traceId,
        issues: err.issues.map((i) => ({ path: i.path.join('.'), code: i.code })),
      },
    });
  }

  if (err instanceof DomainError) {
    const meta = reasonMeta[err.code] || {
      httpStatus: 400,
      retryable: false,
      messageKey: 'err_unknown',
    };
    return res.status(meta.httpStatus).json({
      error: {
        code: err.code,
        messageKey: meta.messageKey,
        retryable: meta.retryable,
        traceId,
        details: err.details || undefined,
      },
    });
  }

  if (err?.type === 'entity.too.large') {
    return res.status(413).json({
      error: {
        code: 'VALIDATION_ERROR',
        messageKey: 'err_payload_too_large',
        retryable: false,
        traceId,
      },
    });
  }

  if (err instanceof SyntaxError && err.status === 400) {
    return res.status(400).json({
      error: {
        code: 'VALIDATION_ERROR',
        messageKey: 'err_malformed_json',
        retryable: false,
        traceId,
      },
    });
  }

  // Redacted internal error log (never leak stack or body to client)
  console.error(JSON.stringify({ level: 'error', traceId, msg: err?.message || 'Internal error' }));
  return res.status(500).json({
    error: {
      code: 'INTERNAL_ERROR',
      messageKey: 'err_internal',
      retryable: true,
      traceId,
    },
  });
}
