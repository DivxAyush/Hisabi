import crypto from 'node:crypto';
import express from 'express';
import jwt from 'jsonwebtoken';
import { z } from 'zod';
import { DomainError } from '../../lib/money.js';
import { hashPhoneForSubject, maskPhone, normalizeIndianMobile } from '../../lib/phone.js';
import { requireAuth } from '../../middleware/auth.js';

const credentialsSchema = z.object({
  phone: z.string().min(6).max(20),
  password: z.string().min(6).max(128),
  deviceId: z.string().min(8).max(128).regex(/^[a-zA-Z0-9_-]+$/),
  deviceLabel: z.string().min(1).max(60).optional(),
}).strict();

const refreshSchema = z.object({
  refreshToken: z.string().min(20).max(1024),
}).strict();

function sha256Hex(str) {
  return crypto.createHash('sha256').update(str, 'utf8').digest('hex');
}

function hashPasswordScrypt(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(password, salt, 64, { N: 16384, r: 8, p: 1 }).toString('hex');
  return `${salt}:${derived}`;
}

function verifyPasswordScrypt(password, stored) {
  const parts = String(stored || '').split(':');
  if (parts.length !== 2) return false;
  const [salt, hexHash] = parts;
  const expected = Buffer.from(hexHash, 'hex');
  const actual = crypto.scryptSync(password, salt, 64, { N: 16384, r: 8, p: 1 });
  return expected.length === actual.length && crypto.timingSafeEqual(expected, actual);
}

function signTokens(config, { ownerId, deviceId, sessionId }) {
  const accessToken = jwt.sign(
    { typ: 'access', sub: ownerId, did: deviceId, sid: sessionId },
    config.jwtAccessSecret,
    { algorithm: 'HS256', expiresIn: config.accessTokenTtlSec }
  );
  const refreshRaw = crypto.randomBytes(48).toString('base64url');
  const refreshToken = `${sessionId}.${refreshRaw}`;
  return { accessToken, refreshToken, refreshHash: sha256Hex(refreshToken) };
}

async function issueDeviceSession({ config, db, owner, deviceId, deviceLabel, now }) {
  await db.collection('devices').updateOne(
    { ownerId: owner.ownerId, deviceId },
    {
      $set: {
        label: deviceLabel || 'Owner Phone',
        lastVerifiedAt: now,
        revokedAt: null,
      },
      $setOnInsert: {
        ownerId: owner.ownerId,
        deviceId,
        createdAt: now,
      },
    },
    { upsert: true }
  );

  const sessionId = `ses_${crypto.randomUUID()}`;
  const tokenFamilyId = `fam_${crypto.randomUUID()}`;
  const tokens = signTokens(config, {
    ownerId: owner.ownerId,
    deviceId,
    sessionId,
  });

  await db.collection('sessions').insertOne({
    sessionId,
    tokenFamilyId,
    ownerId: owner.ownerId,
    deviceId,
    refreshHash: tokens.refreshHash,
    rotatedAt: null,
    revokedAt: null,
    createdAt: now,
    expiresAt: new Date(now.getTime() + config.refreshTokenTtlSec * 1000),
  });

  const shops = await db
    .collection('shops')
    .find({ ownerId: owner.ownerId })
    .project({
      _id: 0,
      shopId: 1,
      displayName: 1,
      ownerName: 1,
      activeWriterDeviceId: 1,
      writerGeneration: 1,
      headRevision: 1,
      expectedWriterSeq: 1,
      updatedAt: 1,
    })
    .toArray();

  return {
    accessToken: tokens.accessToken,
    refreshToken: tokens.refreshToken,
    expiresInSec: config.accessTokenTtlSec,
    ownerId: owner.ownerId,
    deviceId,
    maskedPhone: owner.maskedPhone,
    shops: shops.map((s) => ({
      ...s,
      headRevision: String(s.headRevision ?? 0),
    })),
  };
}

export function createAuthRouter({ config, db, clock = () => new Date() }) {
  const router = express.Router();

  router.post('/register', async (req, res, next) => {
    try {
      const parsed = credentialsSchema.parse(req.body);
      const e164 = normalizeIndianMobile(parsed.phone);
      const phoneSubjectHash = hashPhoneForSubject(e164);
      const now = clock();

      const existing = await db.collection('owners').findOne({ phoneSubjectHash });
      if (existing) {
        throw new DomainError('ACCOUNT_EXISTS', 'An account with this phone number already exists.');
      }

      const owner = {
        ownerId: `own_${crypto.randomUUID()}`,
        phoneSubjectHash,
        maskedPhone: maskPhone(e164),
        passwordHash: hashPasswordScrypt(parsed.password),
        failedLoginAttempts: 0,
        lockUntil: null,
        createdAt: now,
        updatedAt: now,
      };
      await db.collection('owners').insertOne(owner);

      const sessionData = await issueDeviceSession({
        config,
        db,
        owner,
        deviceId: parsed.deviceId,
        deviceLabel: parsed.deviceLabel,
        now,
      });
      res.json(sessionData);
    } catch (err) {
      next(err);
    }
  });

  router.post('/login', async (req, res, next) => {
    try {
      const parsed = credentialsSchema.parse(req.body);
      const e164 = normalizeIndianMobile(parsed.phone);
      const phoneSubjectHash = hashPhoneForSubject(e164);
      const now = clock();

      const owner = await db.collection('owners').findOne({ phoneSubjectHash });
      if (!owner || !owner.passwordHash) {
        throw new DomainError('INVALID_CREDENTIALS', 'Invalid phone number or password.');
      }

      if (owner.lockUntil && new Date(owner.lockUntil).getTime() > now.getTime()) {
        const retryAfterSec = Math.ceil((new Date(owner.lockUntil).getTime() - now.getTime()) / 1000);
        res.setHeader('Retry-After', String(retryAfterSec));
        throw new DomainError('RATE_LIMITED', 'Too many failed attempts. Please wait.', { retryAfterSec });
      }

      const ok = verifyPasswordScrypt(parsed.password, owner.passwordHash);
      if (!ok) {
        const fails = (owner.failedLoginAttempts || 0) + 1;
        const lockUntil = fails >= config.authMaxFailedAttempts
          ? new Date(now.getTime() + config.authLockoutSec * 1000)
          : null;
        await db.collection('owners').updateOne(
          { ownerId: owner.ownerId },
          { $set: { failedLoginAttempts: fails, lockUntil, updatedAt: now } }
        );
        if (lockUntil) {
          res.setHeader('Retry-After', String(config.authLockoutSec));
          throw new DomainError('RATE_LIMITED', 'Too many failed attempts. Account temporarily locked.');
        }
        throw new DomainError('INVALID_CREDENTIALS', 'Invalid phone number or password.');
      }

      if ((owner.failedLoginAttempts || 0) > 0 || owner.lockUntil) {
        await db.collection('owners').updateOne(
          { ownerId: owner.ownerId },
          { $set: { failedLoginAttempts: 0, lockUntil: null, updatedAt: now } }
        );
      }

      const sessionData = await issueDeviceSession({
        config,
        db,
        owner,
        deviceId: parsed.deviceId,
        deviceLabel: parsed.deviceLabel,
        now,
      });
      res.json(sessionData);
    } catch (err) {
      next(err);
    }
  });

  router.post('/refresh', async (req, res, next) => {
    try {
      const parsed = refreshSchema.parse(req.body);
      const now = clock();
      const dotIdx = parsed.refreshToken.indexOf('.');
      if (dotIdx <= 0) {
        throw new DomainError('REAUTH_REQUIRED', 'Malformed refresh token.');
      }
      const sessionId = parsed.refreshToken.slice(0, dotIdx);
      const presentedHash = sha256Hex(parsed.refreshToken);

      const session = await db.collection('sessions').findOne({ sessionId });
      if (!session || session.revokedAt) {
        throw new DomainError('REAUTH_REQUIRED', 'Session revoked.');
      }
      if (new Date(session.expiresAt).getTime() <= now.getTime()) {
        throw new DomainError('REAUTH_REQUIRED', 'Refresh token expired.');
      }

      if (session.rotatedAt || session.refreshHash !== presentedHash) {
        await db.collection('sessions').updateMany(
          { tokenFamilyId: session.tokenFamilyId, revokedAt: null },
          { $set: { revokedAt: now, revokeReason: 'REFRESH_REPLAY_DETECTED' } }
        );
        throw new DomainError('REAUTH_REQUIRED', 'Refresh token replay detected. Reauthentication required.');
      }

      const newSessionId = `ses_${crypto.randomUUID()}`;
      const tokens = signTokens(config, {
        ownerId: session.ownerId,
        deviceId: session.deviceId,
        sessionId: newSessionId,
      });

      const rotated = await db.collection('sessions').findOneAndUpdate(
        { sessionId, rotatedAt: null, revokedAt: null, refreshHash: presentedHash },
        { $set: { rotatedAt: now, replacedBy: newSessionId } },
        { returnDocument: 'after' }
      );
      if (!rotated) {
        throw new DomainError('REAUTH_REQUIRED', 'Concurrent refresh conflict.');
      }

      await db.collection('sessions').insertOne({
        sessionId: newSessionId,
        tokenFamilyId: session.tokenFamilyId,
        ownerId: session.ownerId,
        deviceId: session.deviceId,
        refreshHash: tokens.refreshHash,
        rotatedAt: null,
        revokedAt: null,
        createdAt: now,
        expiresAt: new Date(now.getTime() + config.refreshTokenTtlSec * 1000),
      });

      res.json({
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        expiresInSec: config.accessTokenTtlSec,
      });
    } catch (err) {
      next(err);
    }
  });

  router.post('/logout', requireAuth(config, db), async (req, res, next) => {
    try {
      const now = clock();
      await db.collection('sessions').updateOne(
        { sessionId: req.auth.sessionId },
        { $set: { revokedAt: now, revokeReason: 'USER_LOGOUT' } }
      );
      res.json({ ok: true });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
