import crypto from 'node:crypto';
import express from 'express';
import { z } from 'zod';
import { runInTransaction } from '../../db/mongo.js';
import { DomainError } from '../../lib/money.js';
import { requireAuth, requireShopOwner } from '../../middleware/auth.js';

const prepareSchema = z.object({
  targetDeviceId: z.string().min(8).max(128).regex(/^[a-zA-Z0-9_-]+$/),
  targetDeviceLabel: z.string().trim().min(1).max(60).optional(),
  mode: z.enum(['planned', 'lost_phone']),
}).strict();

const handoverIdSchema = z.object({
  handoverId: z.string().min(8).max(128),
}).strict();

export function createDevicesRouter({ config, client, db, clock = () => new Date() }) {
  const router = express.Router();
  const auth = requireAuth(config, db);

  router.get('/shops/:shopId/devices', auth, async (req, res, next) => {
    try {
      const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const devices = await db
        .collection('devices')
        .find({ ownerId: req.auth.ownerId })
        .project({ _id: 0 })
        .toArray();
      res.json({
        activeWriterDeviceId: shop.activeWriterDeviceId,
        writerGeneration: shop.writerGeneration,
        devices: devices.map((d) => ({
          ...d,
          isActiveWriter: d.deviceId === shop.activeWriterDeviceId,
        })),
      });
    } catch (err) {
      next(err);
    }
  });

  router.post('/shops/:shopId/devices/prepare', auth, async (req, res, next) => {
    try {
      const parsed = prepareSchema.parse(req.body);
      const now = clock();

      const out = await runInTransaction(client, async (session) => {
        const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId, session);
        const handoverId = `ho_${crypto.randomUUID()}`;
        const expiresAt = new Date(now.getTime() + 15 * 60 * 1000);

        await db.collection('devices').updateOne(
          { ownerId: req.auth.ownerId, deviceId: parsed.targetDeviceId },
          {
            $set: {
              label: parsed.targetDeviceLabel || 'New Phone',
              lastVerifiedAt: now,
              revokedAt: null,
            },
            $setOnInsert: {
              ownerId: req.auth.ownerId,
              deviceId: parsed.targetDeviceId,
              createdAt: now,
            },
          },
          { upsert: true, session }
        );

        const doc = {
          handoverId,
          shopId: shop.shopId,
          ownerId: req.auth.ownerId,
          fromDeviceId: shop.activeWriterDeviceId,
          toDeviceId: parsed.targetDeviceId,
          mode: parsed.mode,
          frozenHeadRevision: shop.headRevision,
          previousGeneration: shop.writerGeneration,
          status: 'prepared',
          createdAt: now,
          expiresAt,
        };
        await db.collection('handoverRequests').insertOne(doc, { session });

        return {
          handoverId,
          status: 'prepared',
          frozenHeadRevision: String(shop.headRevision),
          nextGeneration: shop.writerGeneration + 1,
          expiresAt,
        };
      });

      res.json(out);
    } catch (err) {
      next(err);
    }
  });

  router.post('/shops/:shopId/devices/activate', auth, async (req, res, next) => {
    try {
      const parsed = handoverIdSchema.parse(req.body);
      const now = clock();

      const out = await runInTransaction(client, async (session) => {
        const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId, session);
        const ho = await db.collection('handoverRequests').findOne(
          { handoverId: parsed.handoverId, shopId: shop.shopId, ownerId: req.auth.ownerId },
          { session }
        );
        if (!ho) {
          throw new DomainError('NOT_FOUND', 'Handover request not found.');
        }
        if (ho.status === 'activated') {
          return {
            status: 'activated',
            activeWriterDeviceId: shop.activeWriterDeviceId,
            writerGeneration: shop.writerGeneration,
            expectedWriterSeq: shop.expectedWriterSeq,
            headRevision: String(shop.headRevision),
          };
        }
        if (ho.status !== 'prepared') {
          throw new DomainError('STALE_VERSION', 'Handover request is no longer active.');
        }
        if (new Date(ho.expiresAt).getTime() <= now.getTime()) {
          throw new DomainError('STALE_VERSION', 'Handover request expired.');
        }

        const nextGen = shop.writerGeneration + 1;

        await db.collection('handoverRequests').updateOne(
          { handoverId: ho.handoverId },
          { $set: { status: 'activated', activatedAt: now, nextGeneration: nextGen } },
          { session }
        );

        await db.collection('shops').updateOne(
          { shopId: shop.shopId },
          {
            $set: {
              activeWriterDeviceId: ho.toDeviceId,
              writerGeneration: nextGen,
              expectedWriterSeq: 1,
              updatedAt: now,
            },
          },
          { session }
        );

        if (ho.fromDeviceId && ho.fromDeviceId !== ho.toDeviceId) {
          await db.collection('devices').updateOne(
            { ownerId: req.auth.ownerId, deviceId: ho.fromDeviceId },
            { $set: { revokedAt: now } },
            { session }
          );
          await db.collection('sessions').updateMany(
            { ownerId: req.auth.ownerId, deviceId: ho.fromDeviceId, revokedAt: null },
            { $set: { revokedAt: now, revokeReason: 'WRITER_HANDOVER' } },
            { session }
          );
        }

        await db.collection('recoveryAudit').insertOne(
          {
            shopId: shop.shopId,
            ownerId: req.auth.ownerId,
            action: 'WRITER_HANDOVER_ACTIVATED',
            fromDeviceId: ho.fromDeviceId,
            toDeviceId: ho.toDeviceId,
            writerGeneration: nextGen,
            mode: ho.mode,
            createdAt: now,
          },
          { session }
        );

        return {
          status: 'activated',
          activeWriterDeviceId: ho.toDeviceId,
          writerGeneration: nextGen,
          expectedWriterSeq: 1,
          headRevision: String(shop.headRevision),
        };
      });

      res.json(out);
    } catch (err) {
      next(err);
    }
  });

  router.post('/shops/:shopId/devices/cancel', auth, async (req, res, next) => {
    try {
      const parsed = handoverIdSchema.parse(req.body);
      const now = clock();
      await requireShopOwner(db, req.params.shopId, req.auth.ownerId);

      const resUpd = await db.collection('handoverRequests').findOneAndUpdate(
        {
          handoverId: parsed.handoverId,
          shopId: req.params.shopId,
          ownerId: req.auth.ownerId,
          status: 'prepared',
        },
        { $set: { status: 'cancelled', cancelledAt: now } },
        { returnDocument: 'after' }
      );
      if (!resUpd) {
        throw new DomainError('NOT_FOUND', 'Pending handover not found.');
      }
      res.json({ status: 'cancelled', handoverId: parsed.handoverId });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
