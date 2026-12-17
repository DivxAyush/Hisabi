import jwt from 'jsonwebtoken';
import { DomainError } from '../lib/money.js';

export function requireAuth(config, db) {
  return async function authMiddleware(req, _res, next) {
    try {
      const header = req.headers.authorization;
      if (!header || !header.startsWith('Bearer ')) {
        throw new DomainError('REAUTH_REQUIRED', 'Missing bearer token.');
      }
      const token = header.slice(7).trim();
      let payload;
      try {
        payload = jwt.verify(token, config.jwtAccessSecret, { algorithms: ['HS256'] });
      } catch {
        throw new DomainError('REAUTH_REQUIRED', 'Invalid or expired access token.');
      }

      if (!payload || payload.typ !== 'access' || !payload.sub || !payload.sid || !payload.did) {
        throw new DomainError('REAUTH_REQUIRED', 'Malformed token claims.');
      }

      const session = await db.collection('sessions').findOne({
        sessionId: payload.sid,
        ownerId: payload.sub,
        deviceId: payload.did,
      });

      if (!session || session.revokedAt) {
        throw new DomainError('REAUTH_REQUIRED', 'Session revoked.');
      }

      req.auth = {
        ownerId: payload.sub,
        deviceId: payload.did,
        sessionId: payload.sid,
      };
      next();
    } catch (err) {
      next(err);
    }
  };
}

export async function requireShopOwner(db, shopId, ownerId, session = null) {
  const opts = session ? { session } : {};
  const shop = await db.collection('shops').findOne({ shopId }, opts);
  if (!shop) {
    throw new DomainError('NOT_FOUND', 'Shop not found.');
  }
  if (shop.ownerId !== ownerId) {
    throw new DomainError('FORBIDDEN', 'Shop access denied.');
  }
  return shop;
}

export function rejectMongoOperators(obj, path = '') {
  if (obj === null || obj === undefined || typeof obj !== 'object') return;
  if (Array.isArray(obj)) {
    for (let i = 0; i < obj.length; i += 1) {
      rejectMongoOperators(obj[i], `${path}[${i}]`);
    }
    return;
  }
  for (const key of Object.keys(obj)) {
    if (key.startsWith('$') || key.includes('.')) {
      throw new DomainError('VALIDATION_ERROR', `Disallowed key in input: ${path}`);
    }
    rejectMongoOperators(obj[key], `${path}.${key}`);
  }
}
