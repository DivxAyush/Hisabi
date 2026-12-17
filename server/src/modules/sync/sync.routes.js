import crypto from 'node:crypto';
import express from 'express';
import { z } from 'zod';
import { runInTransaction } from '../../db/mongo.js';
import { toShopDay, validateBusinessDay } from '../../lib/dates.js';
import { computeShopPeriodSummary } from '../../lib/ledger_engine.js';
import { DomainError } from '../../lib/money.js';
import { rejectMongoOperators, requireAuth, requireShopOwner } from '../../middleware/auth.js';
import { computeShopIntegrityDigest, pushOperationsBatch } from './sync.service.js';

const pushSchema = z.object({
  schemaVersion: z.number().int().min(1).max(1),
  writerGeneration: z.number().int().min(1),
  operations: z.array(
    z.object({
      opId: z.string().min(4).max(128).regex(/^[a-zA-Z0-9_-]+$/),
      localSeq: z.number().int().min(1),
      type: z.string().min(3).max(64),
      schemaVersion: z.number().int().min(1).max(1).default(1),
      baseCustomerVersion: z.number().int().min(0).optional(),
      recordedAt: z.string().datetime(),
      body: z.record(z.unknown()),
    }).strict()
  ).min(1).max(50),
}).strict();

const resolveSchema = z.object({
  blockedOpId: z.string().min(4).max(128),
  blockedLocalSeq: z.number().int().min(1),
  blockedHash: z.string().length(64),
  resolutionKind: z.enum(['acknowledge_rejected', 'supersede_metadata']),
  reason: z.string().trim().min(1).max(120),
}).strict();

export function createSyncRouter({ config, client, db, clock = () => new Date() }) {
  const router = express.Router();
  const auth = requireAuth(config, db);

  router.post('/shops/:shopId/sync/push', auth, async (req, res, next) => {
    try {
      rejectMongoOperators(req.body);
      const parsed = pushSchema.parse(req.body);
      const result = await pushOperationsBatch({
        client,
        db,
        shopId: req.params.shopId,
        ownerId: req.auth.ownerId,
        deviceId: req.auth.deviceId,
        writerGeneration: parsed.writerGeneration,
        operations: parsed.operations,
        clock,
      });
      res.json(result);
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/sync/pull', auth, async (req, res, next) => {
    try {
      const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const after = Number.parseInt(String(req.query.after ?? '0'), 10);
      const throughParam = req.query.through ? Number.parseInt(String(req.query.through), 10) : null;
      const limit = Math.min(Math.max(Number.parseInt(String(req.query.limit ?? '50'), 10) || 50, 1), 200);

      if (!Number.isInteger(after) || after < 0) {
        throw new DomainError('VALIDATION_ERROR', 'Invalid after cursor.');
      }

      const head = Number(shop.headRevision ?? 0);
      const through = throughParam !== null && Number.isInteger(throughParam)
        ? Math.min(throughParam, head)
        : head;

      const changes = await db
        .collection('changes')
        .find({
          shopId: shop.shopId,
          revision: { $gt: after, $lte: through },
        })
        .sort({ revision: 1 })
        .limit(limit + 1)
        .project({ _id: 0 })
        .toArray();

      const hasMore = changes.length > limit;
      const page = hasMore ? changes.slice(0, limit) : changes;
      const nextCursor = page.length > 0 ? String(page[page.length - 1].revision) : String(after);

      res.json({
        headRevision: String(head),
        throughRevision: String(through),
        nextCursor,
        hasMore,
        changes: page.map((c) => ({ ...c, revision: String(c.revision) })),
      });
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/operations/:opId', auth, async (req, res, next) => {
    try {
      await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const op = await db.collection('operations').findOne(
        { shopId: req.params.shopId, opId: req.params.opId },
        { projection: { _id: 0, receipt: 1, payloadHash: 1, serverRevision: 1 } }
      );
      if (!op) {
        throw new DomainError('NOT_FOUND', 'Operation receipt not found.');
      }
      res.json({
        receipt: op.receipt,
        payloadHash: op.payloadHash,
        serverRevision: String(op.serverRevision),
      });
    } catch (err) {
      next(err);
    }
  });

  router.post('/shops/:shopId/sync/resolve', auth, async (req, res, next) => {
    try {
      rejectMongoOperators(req.body);
      const parsed = resolveSchema.parse(req.body);
      const now = clock();

      const out = await runInTransaction(client, async (session) => {
        const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId, session);
        if (shop.activeWriterDeviceId !== req.auth.deviceId) {
          throw new DomainError('WRITER_REVOKED', 'Only active writer can submit resolution.');
        }
        if (parsed.blockedLocalSeq !== shop.expectedWriterSeq) {
          throw new DomainError('SEQUENCE_GAP', 'Resolution sequence does not match expected writer seq.');
        }
        const existing = await db.collection('operations').findOne(
          { shopId: shop.shopId, opId: parsed.blockedOpId },
          { session }
        );
        if (existing) {
          return { receipt: existing.receipt, headRevision: String(shop.headRevision) };
        }

        const newRevision = Number(shop.headRevision ?? 0) + 1;
        const receipt = {
          opId: parsed.blockedOpId,
          result: 'resolved_rejected',
          revision: String(newRevision),
          resolutionKind: parsed.resolutionKind,
        };

        await db.collection('operations').insertOne(
          {
            shopId: shop.shopId,
            opId: parsed.blockedOpId,
            writerGeneration: shop.writerGeneration,
            localSeq: parsed.blockedLocalSeq,
            type: 'sync.resolve',
            schemaVersion: 1,
            payloadHash: parsed.blockedHash,
            receipt,
            serverRevision: newRevision,
            recordedAt: now,
            createdAt: now,
          },
          { session }
        );

        await db.collection('changes').insertOne(
          {
            shopId: shop.shopId,
            revision: newRevision,
            opId: parsed.blockedOpId,
            type: 'sync.resolve',
            writerGeneration: shop.writerGeneration,
            localSeq: parsed.blockedLocalSeq,
            customerId: null,
            body: {
              resolutionKind: parsed.resolutionKind,
              reason: parsed.reason,
              blockedHash: parsed.blockedHash,
            },
            events: [],
            recordedAt: now,
            createdAt: now,
          },
          { session }
        );

        await db.collection('recoveryAudit').insertOne(
          {
            shopId: shop.shopId,
            ownerId: req.auth.ownerId,
            deviceId: req.auth.deviceId,
            action: 'CONFLICT_RESOLVED',
            opId: parsed.blockedOpId,
            resolutionKind: parsed.resolutionKind,
            createdAt: now,
          },
          { session }
        );

        await db.collection('shops').updateOne(
          { shopId: shop.shopId },
          {
            $set: {
              headRevision: newRevision,
              expectedWriterSeq: shop.expectedWriterSeq + 1,
              updatedAt: now,
            },
          },
          { session }
        );

        return { receipt, headRevision: String(newRevision) };
      });

      res.json(out);
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/integrity', auth, async (req, res, next) => {
    try {
      await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const summary = await computeShopIntegrityDigest(db, req.params.shopId);
      res.json(summary);
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/customers', auth, async (req, res, next) => {
    try {
      await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const limit = Math.min(Math.max(Number.parseInt(String(req.query.limit ?? '50'), 10) || 50, 1), 100);
      const afterId = req.query.after ? String(req.query.after) : null;

      const filter = { shopId: req.params.shopId };
      if (afterId) {
        filter.customerId = { $gt: afterId };
      }

      const customers = await db
        .collection('customers')
        .find(filter)
        .sort({ customerId: 1 })
        .limit(limit)
        .project({ _id: 0 })
        .toArray();

      const balances = await db
        .collection('balances')
        .find({
          shopId: req.params.shopId,
          customerId: { $in: customers.map((c) => c.customerId) },
        })
        .toArray();
      const balMap = new Map(balances.map((b) => [b.customerId, b]));

      res.json({
        customers: customers.map((c) => {
          const b = balMap.get(c.customerId);
          return {
            ...c,
            limitPaise: c.limitPaise ? c.limitPaise.toString() : null,
            balancePaise: b?.balancePaise ? b.balancePaise.toString() : '0',
            oldestDay: b?.oldestDay ?? null,
            status: b?.status ?? 'new',
          };
        }),
        nextAfter: customers.length === limit ? customers[customers.length - 1].customerId : null,
      });
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/customers/:customerId/ledger', auth, async (req, res, next) => {
    try {
      await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const cust = await db.collection('customers').findOne({
        shopId: req.params.shopId,
        customerId: req.params.customerId,
      });
      if (!cust) throw new DomainError('NOT_FOUND', 'Customer not found.');

      const limit = Math.min(Math.max(Number.parseInt(String(req.query.limit ?? '60'), 10) || 60, 1), 200);
      const events = await db
        .collection('ledgerEvents')
        .find({ shopId: req.params.shopId, customerId: req.params.customerId })
        .sort({ businessDay: -1, originalSlot: -1 })
        .limit(limit)
        .project({ _id: 0 })
        .toArray();

      res.json({
        customerId: cust.customerId,
        events: events.map((e) => ({ ...e, amountPaise: e.amountPaise.toString() })),
      });
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/reports/summary', auth, async (req, res, next) => {
    try {
      const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const today = toShopDay(clock());
      const fromDay = validateBusinessDay(String(req.query.from ?? today), today);
      const throughDay = validateBusinessDay(String(req.query.through ?? today), today);
      if (fromDay > throughDay) {
        throw new DomainError('VALIDATION_ERROR', 'from cannot be after through.');
      }

      const rawEvents = await db
        .collection('ledgerEvents')
        .find({ shopId: shop.shopId })
        .toArray();

      const byCust = new Map();
      for (const ev of rawEvents) {
        if (!byCust.has(ev.customerId)) byCust.set(ev.customerId, []);
        byCust.get(ev.customerId).push({
          ...ev,
          amountPaise: BigInt(ev.amountPaise.toString()),
        });
      }

      const summary = computeShopPeriodSummary(byCust, fromDay, throughDay);
      res.json({
        shopId: shop.shopId,
        revision: String(shop.headRevision ?? 0),
        from: summary.from,
        through: summary.through,
        openingPaise: summary.openingPaise.toString(10),
        introducedOpeningPaise: summary.introducedOpeningPaise.toString(10),
        creditsPaise: summary.creditsPaise.toString(10),
        paymentsPaise: summary.paymentsPaise.toString(10),
        closingPaise: summary.closingPaise.toString(10),
        creditsCount: summary.creditsCount,
        paymentsCount: summary.paymentsCount,
      });
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/protection', auth, async (req, res, next) => {
    try {
      const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const latestBackup = await db
        .collection('backupManifests')
        .findOne({}, { sort: { createdAt: -1 }, projection: { _id: 0, backupPath: 0 } });

      res.json({
        shopId: shop.shopId,
        headRevision: String(shop.headRevision ?? 0),
        activeWriterDeviceId: shop.activeWriterDeviceId,
        writerGeneration: shop.writerGeneration,
        expectedWriterSeq: shop.expectedWriterSeq,
        lastSyncUpdatedAt: shop.updatedAt,
        backup: latestBackup
          ? {
              backupId: latestBackup.backupId,
              status: latestBackup.status,
              createdAt: latestBackup.createdAt,
              checksumVerifiedAt: latestBackup.checksumVerifiedAt ?? null,
              restoreDrillVerifiedAt: latestBackup.restoreDrillVerifiedAt ?? null,
              lastErrorCode: latestBackup.lastErrorCode ?? null,
            }
          : {
              status: 'not_configured_or_none',
              createdAt: null,
              checksumVerifiedAt: null,
              restoreDrillVerifiedAt: null,
            },
      });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
