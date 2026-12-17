import express from 'express';
import { z } from 'zod';
import { runInTransaction } from '../../db/mongo.js';
import { DomainError } from '../../lib/money.js';
import { requireAuth } from '../../middleware/auth.js';

const bindShopSchema = z.object({
  shopId: z.string().min(8).max(128).regex(/^[a-zA-Z0-9_-]+$/),
  displayName: z.string().trim().min(1).max(80),
  ownerName: z.string().trim().min(1).max(60).nullable().optional(),
  zone: z.literal('Asia/Kolkata').default('Asia/Kolkata'),
  currency: z.literal('INR').default('INR'),
  createdUtc: z.string().datetime(),
}).strict();

export function createShopsRouter({ config, client, db, clock = () => new Date() }) {
  const router = express.Router();
  const auth = requireAuth(config, db);

  router.get('/me/shops', auth, async (req, res, next) => {
    try {
      const shops = await db
        .collection('shops')
        .find({ ownerId: req.auth.ownerId })
        .project({ _id: 0 })
        .toArray();

      const enriched = await Promise.all(
        shops.map(async (s) => {
          const [customerCount, opCount, balAgg] = await Promise.all([
            db.collection('customers').countDocuments({ shopId: s.shopId }),
            db.collection('operations').countDocuments({ shopId: s.shopId }),
            db.collection('balances').find({ shopId: s.shopId }).toArray(),
          ]);
          const outstandingPaise = balAgg.reduce(
            (acc, b) => acc + BigInt(b.balancePaise?.toString() || '0'),
            0n
          );
          return {
            shopId: s.shopId,
            displayName: s.displayName,
            ownerName: s.ownerName ?? null,
            activeWriterDeviceId: s.activeWriterDeviceId,
            writerGeneration: s.writerGeneration,
            headRevision: String(s.headRevision ?? 0),
            expectedWriterSeq: s.expectedWriterSeq,
            customerCount,
            operationCount: opCount,
            outstandingPaise: outstandingPaise.toString(10),
            updatedAt: s.updatedAt,
          };
        })
      );

      res.json({ shops: enriched });
    } catch (err) {
      next(err);
    }
  });

  router.post('/shops/bind', auth, async (req, res, next) => {
    try {
      const parsed = bindShopSchema.parse(req.body);
      const now = clock();

      const result = await runInTransaction(client, async (session) => {
        const existingSame = await db.collection('shops').findOne(
          { shopId: parsed.shopId },
          { session }
        );

        if (existingSame) {
          if (existingSame.ownerId !== req.auth.ownerId) {
            throw new DomainError('FORBIDDEN', 'Shop belongs to another owner.');
          }
          return {
            status: 'existing',
            shop: {
              shopId: existingSame.shopId,
              displayName: existingSame.displayName,
              ownerName: existingSame.ownerName ?? null,
              activeWriterDeviceId: existingSame.activeWriterDeviceId,
              writerGeneration: existingSame.writerGeneration,
              headRevision: String(existingSame.headRevision ?? 0),
              expectedWriterSeq: existingSame.expectedWriterSeq,
            },
          };
        }

        // Check if owner already holds a different shop -> block merge and return identities!
        const otherShop = await db.collection('shops').findOne(
          { ownerId: req.auth.ownerId, shopId: { $ne: parsed.shopId } },
          { session }
        );
        if (otherShop) {
          const [otherCustomers, otherEntries] = await Promise.all([
            db.collection('customers').countDocuments({ shopId: otherShop.shopId }, { session }),
            db.collection('ledgerEvents').countDocuments({ shopId: otherShop.shopId }, { session }),
          ]);
          throw new DomainError(
            'SHOP_ALREADY_BOUND_OTHER',
            'Owner account already holds another shop.',
            {
              cloudShop: {
                shopId: otherShop.shopId,
                displayName: otherShop.displayName,
                customerCount: otherCustomers,
                entryCount: otherEntries,
              },
              localShop: {
                shopId: parsed.shopId,
                displayName: parsed.displayName,
              },
            }
          );
        }

        const newShop = {
          shopId: parsed.shopId,
          ownerId: req.auth.ownerId,
          displayName: parsed.displayName,
          ownerName: parsed.ownerName ?? null,
          zone: parsed.zone,
          currency: parsed.currency,
          profileVersion: 1,
          ruleVersion: 1,
          activeWriterDeviceId: req.auth.deviceId,
          writerGeneration: 1,
          expectedWriterSeq: 1,
          headRevision: 0,
          createdUtc: new Date(parsed.createdUtc),
          createdAt: now,
          updatedAt: now,
        };
        await db.collection('shops').insertOne(newShop, { session });

        await db.collection('reminderRules').insertOne(
          {
            shopId: parsed.shopId,
            scopeKey: 'shop',
            enabled: false,
            timeMinutes: 9 * 60,
            firstDays: 8,
            overdueDays: 16,
            criticalDays: 31,
            privateNotification: true,
            version: 1,
            updatedAt: now,
          },
          { session }
        );

        await db.collection('recoveryAudit').insertOne(
          {
            shopId: parsed.shopId,
            ownerId: req.auth.ownerId,
            deviceId: req.auth.deviceId,
            action: 'SHOP_BOUND',
            createdAt: now,
          },
          { session }
        );

        return {
          status: 'bound',
          shop: {
            shopId: newShop.shopId,
            displayName: newShop.displayName,
            ownerName: newShop.ownerName,
            activeWriterDeviceId: newShop.activeWriterDeviceId,
            writerGeneration: newShop.writerGeneration,
            headRevision: '0',
            expectedWriterSeq: 1,
          },
        };
      });

      res.json(result);
    } catch (err) {
      next(err);
    }
  });

  return router;
}
