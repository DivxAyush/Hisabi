import crypto from 'node:crypto';
import express from 'express';
import { DomainError } from '../../lib/money.js';
import { requireAuth, requireShopOwner } from '../../middleware/auth.js';
import { computeShopIntegrityDigest } from '../sync/sync.service.js';

export function createBackupRouter({ config, db, clock = () => new Date() }) {
  const router = express.Router();
  const auth = requireAuth(config, db);

  router.post('/shops/:shopId/restore/start', auth, async (req, res, next) => {
    try {
      const shop = await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const integrity = await computeShopIntegrityDigest(db, shop.shopId);
      const now = clock();
      const jobId = `rst_${crypto.randomUUID()}`;

      const job = {
        jobId,
        shopId: shop.shopId,
        ownerId: req.auth.ownerId,
        fixedRevision: Number(shop.headRevision ?? 0),
        customerCount: integrity.customerCount,
        effectiveEntryCount: integrity.effectiveEntryCount,
        totalOutstandingPaise: integrity.totalOutstandingPaise,
        digest: integrity.digest,
        createdAt: now,
        expiresAt: new Date(now.getTime() + 30 * 60 * 1000),
      };
      await db.collection('restoreJobs').insertOne(job);

      res.json({
        jobId,
        shop: {
          shopId: shop.shopId,
          displayName: shop.displayName,
          ownerName: shop.ownerName ?? null,
          zone: shop.zone,
          currency: shop.currency,
          writerGeneration: shop.writerGeneration,
          expectedWriterSeq: shop.expectedWriterSeq,
          headRevision: String(shop.headRevision ?? 0),
        },
        manifest: {
          fixedRevision: String(job.fixedRevision),
          customerCount: job.customerCount,
          effectiveEntryCount: job.effectiveEntryCount,
          totalOutstandingPaise: job.totalOutstandingPaise,
          digest: job.digest,
        },
      });
    } catch (err) {
      next(err);
    }
  });

  router.get('/shops/:shopId/restore/:jobId/chunks', auth, async (req, res, next) => {
    try {
      await requireShopOwner(db, req.params.shopId, req.auth.ownerId);
      const job = await db.collection('restoreJobs').findOne({
        jobId: req.params.jobId,
        shopId: req.params.shopId,
        ownerId: req.auth.ownerId,
      });
      if (!job) {
        throw new DomainError('NOT_FOUND', 'Restore job not found or expired.');
      }

      const kind = String(req.query.kind || 'customers');
      const offset = Math.max(Number.parseInt(String(req.query.offset ?? '0'), 10) || 0, 0);
      const limit = Math.min(Math.max(Number.parseInt(String(req.query.limit ?? '100'), 10) || 100, 1), 250);

      let items = [];
      if (kind === 'customers') {
        const docs = await db
          .collection('customers')
          .find({ shopId: job.shopId })
          .sort({ customerId: 1 })
          .skip(offset)
          .limit(limit + 1)
          .project({ _id: 0 })
          .toArray();
        const hasMore = docs.length > limit;
        items = (hasMore ? docs.slice(0, limit) : docs).map((c) => ({
          ...c,
          limitPaise: c.limitPaise ? c.limitPaise.toString() : null,
        }));
        return res.json({ kind, offset, nextOffset: offset + items.length, hasMore, items });
      }

      if (kind === 'ledgerEvents') {
        const docs = await db
          .collection('ledgerEvents')
          .find({ shopId: job.shopId })
          .sort({ businessDay: 1, originalSlot: 1 })
          .skip(offset)
          .limit(limit + 1)
          .project({ _id: 0 })
          .toArray();
        const hasMore = docs.length > limit;
        items = (hasMore ? docs.slice(0, limit) : docs).map((e) => ({
          ...e,
          amountPaise: e.amountPaise.toString(),
        }));
        return res.json({ kind, offset, nextOffset: offset + items.length, hasMore, items });
      }

      if (kind === 'reminderRules') {
        const docs = await db
          .collection('reminderRules')
          .find({ shopId: job.shopId })
          .project({ _id: 0 })
          .toArray();
        return res.json({ kind, offset: 0, nextOffset: docs.length, hasMore: false, items: docs });
      }

      throw new DomainError('VALIDATION_ERROR', 'Unsupported restore chunk kind.');
    } catch (err) {
      next(err);
    }
  });

  return router;
}
