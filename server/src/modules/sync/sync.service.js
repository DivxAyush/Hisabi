import crypto from 'node:crypto';
import { Long } from 'mongodb';
import { runInTransaction } from '../../db/mongo.js';
import { computeOperationHash, makePostingSlot, sha256Canonical } from '../../lib/canonical.js';
import { toShopDay, validateBusinessDay } from '../../lib/dates.js';
import { replayCustomerLedger } from '../../lib/ledger_engine.js';
import { DomainError, paiseToWire, parsePaise } from '../../lib/money.js';
import { normalizeOptionalPhone } from '../../lib/phone.js';
import { requireShopOwner } from '../../middleware/auth.js';

function normalizeName(name) {
  return name.trim().replace(/\s+/g, ' ').toLowerCase();
}

function toLong(paiseBigInt) {
  return Long.fromString(paiseBigInt.toString(10));
}

function fromLong(val) {
  if (val === null || val === undefined) return 0n;
  return BigInt(val.toString());
}

function validateSafeText(str, maxLen, fieldName) {
  if (typeof str !== 'string') {
    throw new DomainError('VALIDATION_ERROR', `${fieldName} must be a string.`);
  }
  const trimmed = str.trim();
  if (trimmed.length === 0 || trimmed.length > maxLen) {
    throw new DomainError('VALIDATION_ERROR', `${fieldName} length must be 1..${maxLen}.`);
  }
  // Reject ASCII control chars except newline/tab where multiline allowed
  if (/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/.test(trimmed)) {
    throw new DomainError('VALIDATION_ERROR', `${fieldName} contains invalid control characters.`);
  }
  return trimmed;
}

async function rebuildCustomerProjectionsInTx(db, session, shopId, customerId, asOfDay, thresholds, revision) {
  const rawEvents = await db
    .collection('ledgerEvents')
    .find({ shopId, customerId }, { session })
    .sort({ businessDay: 1, originalSlot: 1 })
    .toArray();

  const events = rawEvents.map((e) => ({
    ...e,
    amountPaise: fromLong(e.amountPaise),
  }));

  const replay = replayCustomerLedger(events, asOfDay, thresholds);

  await db.collection('effectiveEntries').deleteMany({ shopId, customerId }, { session });
  if (replay.effectiveEntries.length > 0) {
    await db.collection('effectiveEntries').insertMany(
      replay.effectiveEntries.map((e) => ({
        shopId,
        rootId: e.rootId,
        activeEntryId: e.entryId,
        customerId,
        businessDay: e.businessDay,
        originalSlot: e.originalSlot,
        currentKind: e.kind,
        amountPaise: toLong(e.amountPaise),
        runningAfterPaise: toLong(e.runningAfterPaise),
        cycleId: e.cycleId,
        note: e.note ?? null,
        mode: e.mode ?? null,
        revision,
      })),
      { session }
    );
  }

  await db.collection('openLots').deleteMany({ shopId, customerId }, { session });
  if (replay.openLots.length > 0) {
    await db.collection('openLots').insertMany(
      replay.openLots.map((l) => ({
        shopId,
        customerId,
        sourceEntryId: l.sourceEntryId,
        businessDay: l.businessDay,
        originalSlot: l.originalSlot,
        remainingPaise: toLong(l.remainingPaise),
      })),
      { session }
    );
  }

  await db.collection('allocations').deleteMany({ shopId, customerId }, { session });
  if (replay.allocations.length > 0) {
    await db.collection('allocations').insertMany(
      replay.allocations.map((a) => ({
        shopId,
        customerId,
        paymentId: a.paymentId,
        sourceEntryId: a.sourceEntryId,
        appliedPaise: toLong(a.appliedPaise),
        projectionRevision: revision,
      })),
      { session }
    );
  }

  await db.collection('balances').updateOne(
    { shopId, customerId },
    {
      $set: {
        shopId,
        customerId,
        balancePaise: toLong(replay.balancePaise),
        oldestDay: replay.oldestUnpaidDay,
        status: replay.balancePaise === 0n ? (replay.hasAnyHistory ? 'settled' : 'new') : 'open',
        cycleId: replay.currentCycleId,
        revision,
      },
    },
    { upsert: true, session }
  );

  return replay;
}

async function rebuildDailyTotalsForShopInTx(db, session, shopId, revision) {
  const effectiveAll = await db
    .collection('effectiveEntries')
    .find({ shopId }, { session })
    .toArray();

  const byDay = new Map();
  for (const e of effectiveAll) {
    let row = byDay.get(e.businessDay);
    if (!row) {
      row = {
        shopId,
        day: e.businessDay,
        introducedOpeningPaise: 0n,
        creditPaise: 0n,
        paidPaise: 0n,
        creditCount: 0,
        paidCount: 0,
      };
      byDay.set(e.businessDay, row);
    }
    const amt = fromLong(e.amountPaise);
    if (e.currentKind === 'opening') {
      row.introducedOpeningPaise += amt;
    } else if (e.currentKind === 'credit') {
      row.creditPaise += amt;
      row.creditCount += 1;
    } else if (e.currentKind === 'payment') {
      row.paidPaise += amt;
      row.paidCount += 1;
    }
  }

  await db.collection('dailyTotals').deleteMany({ shopId }, { session });
  if (byDay.size > 0) {
    await db.collection('dailyTotals').insertMany(
      [...byDay.values()].map((r) => ({
        shopId,
        day: r.day,
        introducedOpeningPaise: toLong(r.introducedOpeningPaise),
        creditPaise: toLong(r.creditPaise),
        paidPaise: toLong(r.paidPaise),
        creditCount: r.creditCount,
        paidCount: r.paidCount,
        projectionRevision: revision,
      })),
      { session }
    );
  }
}

export async function applySingleOperationInTx({
  db,
  session,
  shop,
  ownerId,
  deviceId,
  writerGeneration,
  op,
  now,
}) {
  const shopId = shop.shopId;
  const payloadHash = computeOperationHash({
    shopId,
    opId: op.opId,
    writerGeneration,
    localSeq: op.localSeq,
    type: op.type,
    schemaVersion: op.schemaVersion ?? 1,
    baseCustomerVersion: op.baseCustomerVersion ?? 0,
    recordedAt: op.recordedAt,
    body: op.body,
  });

  // 1. Check existing operation receipt first (idempotent retry even after handover/reconnect)
  const existingOp = await db.collection('operations').findOne(
    { shopId, opId: op.opId },
    { session }
  );
  if (existingOp) {
    if (existingOp.payloadHash !== payloadHash) {
      throw new DomainError('IDEMPOTENCY_CONFLICT', 'Operation ID reused with different payload.', {
        opId: op.opId,
      });
    }
    return { receipt: existingOp.receipt, alreadyApplied: true };
  }

  // 2. Check active writer & generation
  if (shop.activeWriterDeviceId !== deviceId || shop.writerGeneration !== writerGeneration) {
    throw new DomainError('WRITER_REVOKED', 'Device is not the active writer for this shop.');
  }

  // 3. Check exact sequence
  if (op.localSeq !== shop.expectedWriterSeq) {
    throw new DomainError('SEQUENCE_GAP', 'Unexpected operation sequence.', {
      expectedSeq: shop.expectedWriterSeq,
      receivedSeq: op.localSeq,
    });
  }

  const serverShopDay = toShopDay(now);
  const rulesDoc = await db.collection('reminderRules').findOne(
    { shopId, scopeKey: 'shop' },
    { session }
  );
  const thresholds = rulesDoc
    ? { first: rulesDoc.firstDays, overdue: rulesDoc.overdueDays, critical: rulesDoc.criticalDays }
    : { first: 8, overdue: 16, critical: 31 };

  const newRevision = Number(shop.headRevision ?? 0) + 1;
  const createdEvents = [];
  let customerVersionOut = null;
  let balancePaiseOut = null;
  const affectedDays = new Set();
  let customerIdAffected = null;

  const body = op.body || {};

  if (op.type === 'shop.bootstrap') {
    // Idempotent bootstrap metadata sync
    const displayName = validateSafeText(body.displayName || shop.displayName, 80, 'displayName');
    const ownerName = body.ownerName ? validateSafeText(body.ownerName, 60, 'ownerName') : shop.ownerName ?? null;
    await db.collection('shops').updateOne(
      { shopId },
      { $set: { displayName, ownerName, updatedAt: now } },
      { session }
    );
  } else if (op.type === 'shop.profile.update') {
    const displayName = validateSafeText(body.displayName, 80, 'displayName');
    const ownerName = body.ownerName ? validateSafeText(body.ownerName, 60, 'ownerName') : null;
    await db.collection('shops').updateOne(
      { shopId },
      { $set: { displayName, ownerName, updatedAt: now }, $inc: { profileVersion: 1 } },
      { session }
    );
  } else if (op.type === 'shop.reminders.update') {
    const firstDays = Number(body.firstDays ?? 8);
    const overdueDays = Number(body.overdueDays ?? 16);
    const criticalDays = Number(body.criticalDays ?? 31);
    if (
      !Number.isInteger(firstDays) ||
      !Number.isInteger(overdueDays) ||
      !Number.isInteger(criticalDays) ||
      firstDays < 1 ||
      !(firstDays < overdueDays) ||
      !(overdueDays < criticalDays) ||
      criticalDays > 3650
    ) {
      throw new DomainError('VALIDATION_ERROR', 'Invalid reminder thresholds.');
    }
    await db.collection('reminderRules').updateOne(
      { shopId, scopeKey: 'shop' },
      {
        $set: {
          enabled: Boolean(body.enabled),
          timeMinutes: Number(body.timeMinutes ?? 540),
          firstDays,
          overdueDays,
          criticalDays,
          privateNotification: body.privateNotification !== false,
          updatedAt: now,
        },
        $inc: { version: 1 },
      },
      { upsert: true, session }
    );
  } else if (op.type === 'customer.create') {
    const customerId = validateSafeText(body.customerId, 128, 'customerId');
    const name = validateSafeText(body.name, 80, 'name');
    const hint = body.hint ? validateSafeText(body.hint, 60, 'hint') : null;
    const phone = normalizeOptionalPhone(body.phone);
    const limitPaise = body.limitPaise ? parsePaise(body.limitPaise) : null;
    const localRef = body.localRef ? validateSafeText(body.localRef, 24, 'localRef') : '#001';

    const existingCust = await db.collection('customers').findOne({ shopId, customerId }, { session });
    if (existingCust) {
      throw new DomainError('VALIDATION_ERROR', 'Customer ID already exists.');
    }

    await db.collection('customers').insertOne(
      {
        shopId,
        customerId,
        name,
        normalizedName: normalizeName(name),
        phone,
        hint,
        limitPaise: limitPaise ? toLong(limitPaise) : null,
        localRef,
        version: 1,
        createdUtc: new Date(op.recordedAt),
        lastRecordedUtc: new Date(op.recordedAt),
      },
      { session }
    );

    customerIdAffected = customerId;
    customerVersionOut = 1;
    balancePaiseOut = '0';

    if (body.openingEntry) {
      const openAmt = parsePaise(body.openingEntry.amountPaise);
      const openDay = validateBusinessDay(body.openingEntry.businessDay, serverShopDay);
      const openId = validateSafeText(body.openingEntry.entryId, 128, 'openingEntry.entryId');
      const note = body.openingEntry.note ? validateSafeText(body.openingEntry.note, 240, 'note') : null;
      const ev = {
        shopId,
        entryId: openId,
        opId: op.opId,
        customerId,
        rootId: openId,
        targetId: null,
        eventRole: 'original',
        kind: 'opening',
        amountPaise: toLong(openAmt),
        businessDay: openDay,
        originalSlot: makePostingSlot(writerGeneration, op.localSeq, 0, openId),
        note,
        mode: null,
        reason: null,
        actorId: ownerId,
        createdUtc: new Date(op.recordedAt),
      };
      await db.collection('ledgerEvents').insertOne(ev, { session });
      createdEvents.push({ ...ev, amountPaise: paiseToWire(openAmt) });
      affectedDays.add(openDay);
      const replay = await rebuildCustomerProjectionsInTx(
        db,
        session,
        shopId,
        customerId,
        serverShopDay,
        thresholds,
        newRevision
      );
      balancePaiseOut = paiseToWire(replay.balancePaise);
    } else {
      await db.collection('balances').insertOne(
        {
          shopId,
          customerId,
          balancePaise: Long.fromInt(0),
          oldestDay: null,
          status: 'new',
          cycleId: null,
          revision: newRevision,
        },
        { session }
      );
    }
  } else if (op.type === 'customer.update') {
    const customerId = validateSafeText(body.customerId, 128, 'customerId');
    const cust = await db.collection('customers').findOne({ shopId, customerId }, { session });
    if (!cust) throw new DomainError('NOT_FOUND', 'Customer not found.');
    if ((op.baseCustomerVersion ?? 0) !== cust.version) {
      throw new DomainError('STALE_VERSION', 'Customer record modified.', {
        expectedVersion: cust.version,
      });
    }
    const name = validateSafeText(body.name, 80, 'name');
    const hint = body.hint ? validateSafeText(body.hint, 60, 'hint') : null;
    const phone = normalizeOptionalPhone(body.phone);
    const limitPaise = body.limitPaise ? parsePaise(body.limitPaise) : null;
    const nextVersion = cust.version + 1;
    await db.collection('customers').updateOne(
      { shopId, customerId },
      {
        $set: {
          name,
          normalizedName: normalizeName(name),
          phone,
          hint,
          limitPaise: limitPaise ? toLong(limitPaise) : null,
          version: nextVersion,
        },
      },
      { session }
    );
    customerIdAffected = customerId;
    customerVersionOut = nextVersion;
  } else if (op.type === 'customer.reminder.update') {
    const customerId = validateSafeText(body.customerId, 128, 'customerId');
    const cust = await db.collection('customers').findOne({ shopId, customerId }, { session });
    if (!cust) throw new DomainError('NOT_FOUND', 'Customer not found.');
    const snoozeUntilDay = body.snoozeUntilDay ? validateBusinessDay(body.snoozeUntilDay, null) : null;
    await db.collection('reminderRules').updateOne(
      { shopId, scopeKey: `customer:${customerId}` },
      {
        $set: {
          shopId,
          scopeKey: `customer:${customerId}`,
          customerId,
          muted: Boolean(body.muted),
          snoozeUntilDay,
          updatedAt: now,
        },
      },
      { upsert: true, session }
    );
    customerIdAffected = customerId;
  } else if (op.type === 'ledger.credit' || op.type === 'ledger.payment') {
    const customerId = validateSafeText(body.customerId, 128, 'customerId');
    const cust = await db.collection('customers').findOne({ shopId, customerId }, { session });
    if (!cust) throw new DomainError('NOT_FOUND', 'Customer not found.');
    if (op.baseCustomerVersion !== undefined && op.baseCustomerVersion !== cust.version) {
      throw new DomainError('STALE_VERSION', 'Customer version mismatch.', {
        expectedVersion: cust.version,
      });
    }
    const entryId = validateSafeText(body.entryId, 128, 'entryId');
    const amountPaise = parsePaise(body.amountPaise);
    const businessDay = validateBusinessDay(body.businessDay, serverShopDay);
    const note = body.note ? validateSafeText(body.note, 240, 'note') : null;
    const kind = op.type === 'ledger.credit' ? 'credit' : 'payment';
    let mode = null;
    if (kind === 'payment' && body.mode) {
      if (!['cash', 'upi', 'bank', 'other'].includes(body.mode)) {
        throw new DomainError('VALIDATION_ERROR', 'Invalid payment mode.');
      }
      mode = body.mode;
    }

    const ev = {
      shopId,
      entryId,
      opId: op.opId,
      customerId,
      rootId: entryId,
      targetId: null,
      eventRole: 'original',
      kind,
      amountPaise: toLong(amountPaise),
      businessDay,
      originalSlot: makePostingSlot(writerGeneration, op.localSeq, 0, entryId),
      note,
      mode,
      reason: null,
      actorId: ownerId,
      createdUtc: new Date(op.recordedAt),
    };
    await db.collection('ledgerEvents').insertOne(ev, { session });
    createdEvents.push({ ...ev, amountPaise: paiseToWire(amountPaise) });
    affectedDays.add(businessDay);

    const replay = await rebuildCustomerProjectionsInTx(
      db,
      session,
      shopId,
      customerId,
      serverShopDay,
      thresholds,
      newRevision
    );
    const nextVersion = cust.version + 1;
    await db.collection('customers').updateOne(
      { shopId, customerId },
      { $set: { version: nextVersion, lastRecordedUtc: new Date(op.recordedAt) } },
      { session }
    );
    customerIdAffected = customerId;
    customerVersionOut = nextVersion;
    balancePaiseOut = paiseToWire(replay.balancePaise);
  } else if (op.type === 'ledger.reverse' || op.type === 'ledger.correct') {
    const customerId = validateSafeText(body.customerId, 128, 'customerId');
    const cust = await db.collection('customers').findOne({ shopId, customerId }, { session });
    if (!cust) throw new DomainError('NOT_FOUND', 'Customer not found.');
    const targetEntryId = validateSafeText(body.targetEntryId, 128, 'targetEntryId');
    const reversalId = validateSafeText(body.reversalId, 128, 'reversalId');
    const reason = validateSafeText(body.reason, 120, 'reason');

    const target = await db.collection('ledgerEvents').findOne(
      { shopId, customerId, entryId: targetEntryId },
      { session }
    );
    if (!target) {
      throw new DomainError('NOT_FOUND', 'Target ledger entry not found.');
    }
    if (target.eventRole === 'reversal') {
      throw new DomainError('VALIDATION_ERROR', 'Cannot reverse a reversal event.');
    }
    const existingRev = await db.collection('ledgerEvents').findOne(
      { shopId, targetId: targetEntryId, eventRole: 'reversal' },
      { session }
    );
    if (existingRev) {
      throw new DomainError('ALREADY_REVERSED', 'Target entry has already been reversed.');
    }

    const revEvent = {
      shopId,
      entryId: reversalId,
      opId: op.opId,
      customerId,
      rootId: target.rootId || target.entryId,
      targetId: target.entryId,
      eventRole: 'reversal',
      kind: target.kind,
      amountPaise: target.amountPaise,
      businessDay: target.businessDay,
      originalSlot: makePostingSlot(writerGeneration, op.localSeq, 0, reversalId),
      note: null,
      mode: null,
      reason,
      actorId: ownerId,
      createdUtc: new Date(op.recordedAt),
    };
    await db.collection('ledgerEvents').insertOne(revEvent, { session });
    createdEvents.push({ ...revEvent, amountPaise: paiseToWire(fromLong(target.amountPaise)) });
    affectedDays.add(target.businessDay);

    if (op.type === 'ledger.correct') {
      const replacementId = validateSafeText(body.replacementId, 128, 'replacementId');
      const newAmount = parsePaise(body.amountPaise);
      const newNote = body.note ? validateSafeText(body.note, 240, 'note') : null;
      let newMode = target.mode ?? null;
      if (target.kind === 'payment' && body.mode !== undefined) {
        if (body.mode !== null && !['cash', 'upi', 'bank', 'other'].includes(body.mode)) {
          throw new DomainError('VALIDATION_ERROR', 'Invalid payment mode.');
        }
        newMode = body.mode;
      }
      const repEvent = {
        shopId,
        entryId: replacementId,
        opId: op.opId,
        customerId,
        rootId: target.rootId || target.entryId,
        targetId: target.entryId,
        eventRole: 'replacement',
        kind: target.kind,
        amountPaise: toLong(newAmount),
        businessDay: target.businessDay,
        originalSlot: target.originalSlot,
        note: newNote,
        mode: newMode,
        reason,
        actorId: ownerId,
        createdUtc: new Date(op.recordedAt),
      };
      await db.collection('ledgerEvents').insertOne(repEvent, { session });
      createdEvents.push({ ...repEvent, amountPaise: paiseToWire(newAmount) });
    }

    const replay = await rebuildCustomerProjectionsInTx(
      db,
      session,
      shopId,
      customerId,
      serverShopDay,
      thresholds,
      newRevision
    );
    const nextVersion = cust.version + 1;
    await db.collection('customers').updateOne(
      { shopId, customerId },
      { $set: { version: nextVersion, lastRecordedUtc: new Date(op.recordedAt) } },
      { session }
    );
    customerIdAffected = customerId;
    customerVersionOut = nextVersion;
    balancePaiseOut = paiseToWire(replay.balancePaise);
  } else {
    throw new DomainError('VALIDATION_ERROR', `Unsupported operation type: ${op.type}`);
  }

  if (affectedDays.size > 0) {
    await rebuildDailyTotalsForShopInTx(db, session, shopId, newRevision);
  }

  const receipt = {
    opId: op.opId,
    result: 'accepted',
    revision: String(newRevision),
    customerId: customerIdAffected,
    customerVersion: customerVersionOut,
    balancePaise: balancePaiseOut,
  };

  await db.collection('operations').insertOne(
    {
      shopId,
      opId: op.opId,
      writerGeneration,
      localSeq: op.localSeq,
      type: op.type,
      schemaVersion: op.schemaVersion ?? 1,
      payloadHash,
      receipt,
      serverRevision: newRevision,
      recordedAt: new Date(op.recordedAt),
      createdAt: now,
    },
    { session }
  );

  await db.collection('changes').insertOne(
    {
      shopId,
      revision: newRevision,
      opId: op.opId,
      type: op.type,
      writerGeneration,
      localSeq: op.localSeq,
      customerId: customerIdAffected,
      body: op.body,
      events: createdEvents.map(({ _id, ...rest }) => rest),
      recordedAt: new Date(op.recordedAt),
      createdAt: now,
    },
    { session }
  );

  await db.collection('shops').updateOne(
    { shopId },
    {
      $set: {
        headRevision: newRevision,
        expectedWriterSeq: shop.expectedWriterSeq + 1,
        updatedAt: now,
      },
    },
    { session }
  );

  return { receipt, alreadyApplied: false };
}

export async function pushOperationsBatch({
  client,
  db,
  shopId,
  ownerId,
  deviceId,
  writerGeneration,
  operations,
  clock = () => new Date(),
}) {
  const receipts = [];
  let blocked = null;
  let headRevision = '0';

  const initialShop = await requireShopOwner(db, shopId, ownerId);
  headRevision = String(initialShop.headRevision ?? 0);

  for (const op of operations) {
    try {
      const outcome = await runInTransaction(client, async (session) => {
        const shop = await requireShopOwner(db, shopId, ownerId, session);
        const res = await applySingleOperationInTx({
          db,
          session,
          shop,
          ownerId,
          deviceId,
          writerGeneration,
          op,
          now: clock(),
        });
        const updatedShop = await db.collection('shops').findOne({ shopId }, { session });
        return { ...res, headRevision: String(updatedShop.headRevision ?? 0) };
      });
      receipts.push(outcome.receipt);
      headRevision = outcome.headRevision;
    } catch (err) {
      if (err instanceof DomainError) {
        blocked = {
          opId: op.opId,
          localSeq: op.localSeq,
          code: err.code,
          details: err.details || undefined,
        };
        break;
      }
      throw err;
    }
  }

  return { receipts, headRevision, blocked };
}

export async function computeShopIntegrityDigest(db, shopId) {
  const [shop, customers, balances, effectiveCount] = await Promise.all([
    db.collection('shops').findOne({ shopId }),
    db.collection('customers').find({ shopId }).sort({ customerId: 1 }).toArray(),
    db.collection('balances').find({ shopId }).sort({ customerId: 1 }).toArray(),
    db.collection('effectiveEntries').countDocuments({ shopId }),
  ]);

  let totalOutstanding = 0n;
  const perCustomer = balances.map((b) => {
    const bal = fromLong(b.balancePaise);
    totalOutstanding += bal;
    return [b.customerId, bal.toString(10)];
  });

  const digest = sha256Canonical({
    shopId,
    headRevision: String(shop?.headRevision ?? 0),
    customerCount: customers.length,
    effectiveEntryCount: effectiveCount,
    totalOutstandingPaise: totalOutstanding.toString(10),
    perCustomer,
  });

  return {
    shopId,
    headRevision: String(shop?.headRevision ?? 0),
    customerCount: customers.length,
    effectiveEntryCount: effectiveCount,
    totalOutstandingPaise: totalOutstanding.toString(10),
    digest,
  };
}
