import crypto from 'node:crypto';
import express from 'express';
import jwt from 'jsonwebtoken';
import { z } from 'zod';
import { DomainError } from '../../lib/money.js';
import { hashPhoneForSubject, maskPhone, normalizeIndianMobile } from '../../lib/phone.js';
import { requireAuth } from '../../middleware/auth.js';

const otpRequestSchema = z.object({
  phone: z.string().min(6).max(20),
  deviceId: z.string().min(8).max(128).regex(/^[a-zA-Z0-9_-]+$/),
  deviceLabel: z.string().min(1).max(60).optional(),
}).strict();

const otpVerifySchema = z.object({
  challengeId: z.string().min(8).max(128),
  code: z.string().regex(/^\d{6}$/),
  deviceId: z.string().min(8).max(128).regex(/^[a-zA-Z0-9_-]+$/),
  deviceLabel: z.string().min(1).max(60).optional(),
}).strict();

const refreshSchema = z.object({
  refreshToken: z.string().min(20).max(1024),
}).strict();

function sha256Hex(str) {
  return crypto.createHash('sha256').update(str, 'utf8').digest('hex');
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

export function createAuthRouter({ config, db, clock = () => new Date() }) {
  const router = express.Router();

  router.post('/otp/request', async (req, res, next) => {
    try {
      const parsed = otpRequestSchema.parse(req.body);
      if (config.isProd && config.otpProvider === 'dev') {
        throw new DomainError('PROVIDER_UNAVAILABLE', 'Dev OTP adapter disallowed in production.');
      }
      if (!['dev', 'webhook'].includes(config.otpProvider)) {
        throw new DomainError('PROVIDER_UNAVAILABLE', 'OTP provider not configured.');
      }

      const e164 = normalizeIndianMobile(parsed.phone);
      const phoneSubjectHash = hashPhoneForSubject(e164);
      const now = clock();

      // Rate-limit recent sends per phone subject
      const latest = await db.collection('otpChallenges').findOne(
        { phoneSubjectHash },
        { sort: { createdAt: -1 } }
      );
      if (latest) {
        const elapsedSec = Math.floor((now.getTime() - new Date(latest.createdAt).getTime()) / 1000);
        if (elapsedSec < config.otpResendCooldownSec) {
          res.setHeader('Retry-After', String(config.otpResendCooldownSec - elapsedSec));
          throw new DomainError('RATE_LIMITED', 'Please wait before requesting another OTP.', {
            retryAfterSec: config.otpResendCooldownSec - elapsedSec,
          });
        }
      }

      const code =
        config.otpProvider === 'dev' && /^\d{6}$/.test(config.otpDevFixedCode)
          ? config.otpDevFixedCode
          : String(crypto.randomInt(100000, 1000000));

      const challengeId = `otp_${crypto.randomUUID()}`;
      const expiresAt = new Date(now.getTime() + config.otpExpirySec * 1000);

      await db.collection('otpChallenges').insertOne({
        challengeId,
        phoneSubjectHash,
        maskedPhone: maskPhone(e164),
        deviceId: parsed.deviceId,
        codeHash: sha256Hex(`${challengeId}:${code}`),
        attempts: 0,
        maxAttempts: config.otpMaxAttempts,
        consumedAt: null,
        createdAt: now,
        expiresAt,
      });

      const response = {
        challengeId,
        maskedPhone: maskPhone(e164),
        resendAfterSec: config.otpResendCooldownSec,
        expiresInSec: config.otpExpirySec,
        mode: config.otpProvider === 'dev' ? 'DEV' : 'LIVE',
      };
      if (config.otpProvider === 'dev' && !config.isProd) {
        response.devOtpPreview = code;
      }

      res.json(response);
    } catch (err) {
      next(err);
    }
  });

  router.post('/otp/verify', async (req, res, next) => {
    try {
      const parsed = otpVerifySchema.parse(req.body);
      const now = clock();

      const challenge = await db.collection('otpChallenges').findOne({
        challengeId: parsed.challengeId,
      });

      if (!challenge || challenge.consumedAt) {
        throw new DomainError('INVALID_OTP', 'Invalid or already used OTP challenge.');
      }
      if (new Date(challenge.expiresAt).getTime() <= now.getTime()) {
        throw new DomainError('OTP_EXPIRED', 'OTP has expired.');
      }
      if (challenge.attempts >= challenge.maxAttempts) {
        throw new DomainError('RATE_LIMITED', 'Maximum OTP attempts reached.');
      }

      const expectedHash = Buffer.from(challenge.codeHash, 'hex');
      const actualHash = Buffer.from(sha256Hex(`${parsed.challengeId}:${parsed.code}`), 'hex');
      const matches =
        expectedHash.length === actualHash.length &&
        crypto.timingSafeEqual(expectedHash, actualHash);

      if (!matches) {
        await db.collection('otpChallenges').updateOne(
          { challengeId: parsed.challengeId, consumedAt: null },
          { $inc: { attempts: 1 } }
        );
        throw new DomainError('INVALID_OTP', 'Incorrect OTP code.');
      }

      // Single-use atomic consume
      const consumed = await db.collection('otpChallenges').findOneAndUpdate(
        {
          challengeId: parsed.challengeId,
          consumedAt: null,
          attempts: { $lt: challenge.maxAttempts },
        },
        { $set: { consumedAt: now } },
        { returnDocument: 'after' }
      );
      if (!consumed) {
        throw new DomainError('INVALID_OTP', 'OTP challenge already consumed.');
      }

      // Upsert owner by phoneSubjectHash
      let owner = await db.collection('owners').findOne({
        phoneSubjectHash: challenge.phoneSubjectHash,
      });
      if (!owner) {
        owner = {
          ownerId: `own_${crypto.randomUUID()}`,
          phoneSubjectHash: challenge.phoneSubjectHash,
          maskedPhone: challenge.maskedPhone,
          createdAt: now,
          updatedAt: now,
        };
        await db.collection('owners').insertOne(owner);
      }

      // Upsert device
      await db.collection('devices').updateOne(
        { ownerId: owner.ownerId, deviceId: parsed.deviceId },
        {
          $set: {
            label: parsed.deviceLabel || 'Owner Phone',
            lastVerifiedAt: now,
            revokedAt: null,
          },
          $setOnInsert: {
            ownerId: owner.ownerId,
            deviceId: parsed.deviceId,
            createdAt: now,
          },
        },
        { upsert: true }
      );

      const sessionId = `ses_${crypto.randomUUID()}`;
      const tokenFamilyId = `fam_${crypto.randomUUID()}`;
      const tokens = signTokens(config, {
        ownerId: owner.ownerId,
        deviceId: parsed.deviceId,
        sessionId,
      });

      await db.collection('sessions').insertOne({
        sessionId,
        tokenFamilyId,
        ownerId: owner.ownerId,
        deviceId: parsed.deviceId,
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

      res.json({
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        expiresInSec: config.accessTokenTtlSec,
        ownerId: owner.ownerId,
        deviceId: parsed.deviceId,
        maskedPhone: owner.maskedPhone,
        shops: shops.map((s) => ({
          ...s,
          headRevision: String(s.headRevision ?? 0),
        })),
      });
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

      // Replay detection: if token was already rotated or hash mismatches, revoke the entire token family!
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
