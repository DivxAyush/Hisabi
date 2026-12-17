import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { sha256Canonical } from '../../lib/canonical.js';
import { toShopDay } from '../../lib/dates.js';
import { replayCustomerLedger } from '../../lib/ledger_engine.js';
import { addCheckedPaise, DomainError } from '../../lib/money.js';

function deriveAesKey(secret, salt) {
  return crypto.scryptSync(secret, salt, 32, { N: 16384, r: 8, p: 1 });
}

export function encryptBackupPayload(plaintextObj, encryptionSecret) {
  if (!encryptionSecret || encryptionSecret.length < 16) {
    throw new DomainError('VALIDATION_ERROR', 'Backup encryption secret is missing or too short.');
  }
  const salt = crypto.randomBytes(16);
  const iv = crypto.randomBytes(12);
  const key = deriveAesKey(encryptionSecret, salt);
  const jsonBytes = Buffer.from(JSON.stringify(plaintextObj), 'utf8');
  const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);
  const encrypted = Buffer.concat([cipher.update(jsonBytes), cipher.final()]);
  const authTag = cipher.getAuthTag();
  const envelope = {
    format: 'hisabi-server-backup-v1',
    salt: salt.toString('base64'),
    iv: iv.toString('base64'),
    authTag: authTag.toString('base64'),
    ciphertext: encrypted.toString('base64'),
  };
  const raw = Buffer.from(JSON.stringify(envelope), 'utf8');
  const checksum = crypto.createHash('sha256').update(raw).digest('hex');
  return { raw, checksum };
}

export function decryptBackupPayload(rawBuffer, encryptionSecret) {
  let envelope;
  try {
    envelope = JSON.parse(rawBuffer.toString('utf8'));
  } catch {
    throw new DomainError('RESTORE_MISMATCH', 'Corrupted or truncated backup archive.');
  }
  if (envelope?.format !== 'hisabi-server-backup-v1') {
    throw new DomainError('RESTORE_MISMATCH', 'Unsupported backup archive format.');
  }
  try {
    const salt = Buffer.from(envelope.salt, 'base64');
    const iv = Buffer.from(envelope.iv, 'base64');
    const authTag = Buffer.from(envelope.authTag, 'base64');
    const ciphertext = Buffer.from(envelope.ciphertext, 'base64');
    const key = deriveAesKey(encryptionSecret, salt);
    const decipher = crypto.createDecipheriv('aes-256-gcm', key, iv);
    decipher.setAuthTag(authTag);
    const plaintext = Buffer.concat([decipher.update(ciphertext), decipher.final()]);
    return JSON.parse(plaintext.toString('utf8'));
  } catch {
    throw new DomainError('RESTORE_MISMATCH', 'Invalid backup key or tampered archive.');
  }
}

export async function runEncryptedServerBackup({ db, backupDir, encryptionSecret, clock = () => new Date() }) {
  const now = clock();
  const backupId = `bk_${now.toISOString().replace(/[:.]/g, '-')}_${crypto.randomBytes(4).toString('hex')}`;
  await fs.mkdir(backupDir, { recursive: true });

  const shops = await db.collection('shops').find({}).project({ _id: 0 }).toArray();
  const shopSnapshots = [];

  for (const shop of shops) {
    const rev = Number(shop.headRevision ?? 0);
    const [customers, events, rules, operations] = await Promise.all([
      db.collection('customers').find({ shopId: shop.shopId }).project({ _id: 0 }).toArray(),
      db.collection('ledgerEvents').find({ shopId: shop.shopId }).project({ _id: 0 }).toArray(),
      db.collection('reminderRules').find({ shopId: shop.shopId }).project({ _id: 0 }).toArray(),
      db.collection('operations').find({ shopId: shop.shopId, serverRevision: { $lte: rev } }).project({ _id: 0 }).toArray(),
    ]);

    const eventsByCust = new Map();
    for (const ev of events) {
      if (!eventsByCust.has(ev.customerId)) eventsByCust.set(ev.customerId, []);
      eventsByCust.get(ev.customerId).push({
        ...ev,
        amountPaise: ev.amountPaise.toString(),
      });
    }

    let totalOutstanding = 0n;
    const today = toShopDay(now);
    for (const c of customers) {
      const custEvents = (eventsByCust.get(c.customerId) || []).map((e) => ({
        ...e,
        amountPaise: BigInt(e.amountPaise),
      }));
      const replay = replayCustomerLedger(custEvents, today);
      totalOutstanding = addCheckedPaise(totalOutstanding, replay.balancePaise);
    }

    shopSnapshots.push({
      shop: { ...shop, headRevision: String(rev) },
      customers: customers.map((c) => ({
        ...c,
        limitPaise: c.limitPaise ? c.limitPaise.toString() : null,
      })),
      ledgerEvents: events.map((e) => ({ ...e, amountPaise: e.amountPaise.toString() })),
      reminderRules: rules,
      operations,
      expectedCounts: {
        customers: customers.length,
        ledgerEvents: events.length,
        operations: operations.length,
        outstandingPaise: totalOutstanding.toString(10),
      },
    });
  }

  const payload = {
    version: 1,
    backupId,
    createdAt: now.toISOString(),
    shopSnapshots,
    manifestDigest: sha256Canonical(
      shopSnapshots.map((s) => ({
        shopId: s.shop.shopId,
        rev: s.shop.headRevision,
        counts: s.expectedCounts,
      }))
    ),
  };

  const { raw, checksum } = encryptBackupPayload(payload, encryptionSecret);
  const filePath = path.join(backupDir, `${backupId}.hisabi.bak`);
  await fs.writeFile(filePath, raw);

  // Verify checksum independently
  const written = await fs.readFile(filePath);
  const actualChecksum = crypto.createHash('sha256').update(written).digest('hex');
  if (actualChecksum !== checksum) {
    throw new Error('BACKUP_CHECKSUM_VERIFICATION_FAILED');
  }

  const manifest = {
    backupId,
    status: 'checksum_verified',
    shopCount: shopSnapshots.length,
    checksum,
    sizeBytes: written.length,
    backupPath: filePath,
    createdAt: now,
    checksumVerifiedAt: now,
    restoreDrillVerifiedAt: null,
  };
  await db.collection('backupManifests').insertOne(manifest);
  return manifest;
}

export async function verifyAndDrillBackup({ db, backupId, encryptionSecret, clock = () => new Date() }) {
  const manifest = await db.collection('backupManifests').findOne({ backupId });
  if (!manifest) {
    throw new DomainError('NOT_FOUND', 'Backup manifest not found.');
  }

  const raw = await fs.readFile(manifest.backupPath);
  const checksum = crypto.createHash('sha256').update(raw).digest('hex');
  if (checksum !== manifest.checksum) {
    throw new DomainError('RESTORE_MISMATCH', 'Backup archive checksum mismatch.');
  }

  const decoded = decryptBackupPayload(raw, encryptionSecret);
  const today = toShopDay(clock());

  for (const snap of decoded.shopSnapshots) {
    if (snap.customers.length !== snap.expectedCounts.customers) {
      throw new DomainError('RESTORE_MISMATCH', 'Restored customer count mismatch.');
    }
    if (snap.ledgerEvents.length !== snap.expectedCounts.ledgerEvents) {
      throw new DomainError('RESTORE_MISMATCH', 'Restored event count mismatch.');
    }
    const byCust = new Map();
    for (const ev of snap.ledgerEvents) {
      if (!byCust.has(ev.customerId)) byCust.set(ev.customerId, []);
      byCust.get(ev.customerId).push({
        ...ev,
        amountPaise: BigInt(ev.amountPaise),
      });
    }
    let recomputedOutstanding = 0n;
    for (const c of snap.customers) {
      const replay = replayCustomerLedger(byCust.get(c.customerId) || [], today);
      recomputedOutstanding = addCheckedPaise(recomputedOutstanding, replay.balancePaise);
    }
    if (recomputedOutstanding.toString(10) !== snap.expectedCounts.outstandingPaise) {
      throw new DomainError('RESTORE_MISMATCH', 'Restored outstanding balance mismatch.');
    }
  }

  const verifiedAt = clock();
  await db.collection('backupManifests').updateOne(
    { backupId },
    { $set: { status: 'restore_tested', restoreDrillVerifiedAt: verifiedAt } }
  );

  return {
    backupId,
    status: 'restore_tested',
    shopCount: decoded.shopSnapshots.length,
    restoreDrillVerifiedAt: verifiedAt,
  };
}
