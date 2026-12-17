import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import request from 'supertest';
import { MongoMemoryReplSet } from 'mongodb-memory-server';

import { loadConfig } from '../src/config/env.js';
import { connectMongo, ensureIndexes } from '../src/db/mongo.js';
import { createApp } from '../src/app.js';
import {
  decryptBackupPayload,
  runEncryptedServerBackup,
  verifyAndDrillBackup,
} from '../src/modules/backup/backup.service.js';

let replset;
let client;
let db;
let app;
let config;
let tempBackupDir;

const FIXED_NOW = new Date('2026-12-17T10:00:00.000Z');

test.before(async () => {
  replset = await MongoMemoryReplSet.create({
    replSet: { count: 1, storageEngine: 'wiredTiger' },
  });
  tempBackupDir = await fs.mkdtemp(path.join(os.tmpdir(), 'hisabi-bk-'));
  config = loadConfig({
    NODE_ENV: 'test',
    MONGODB_URI: replset.getUri(),
    MONGODB_DB_NAME: 'hisabi_test',
    JWT_ACCESS_SECRET: 'test-access-secret-must-be-at-least-32-chars',
    JWT_REFRESH_SECRET: 'test-refresh-secret-must-be-at-least-32-chars',
    AUTH_MAX_FAILED_ATTEMPTS: '3',
    AUTH_LOCKOUT_SEC: '60',
    BACKUP_DIR: tempBackupDir,
    BACKUP_ENCRYPTION_KEY: 'test-backup-encryption-secret-32-bytes!',
  });

  const conn = await connectMongo(config.mongoUri, config.mongoDbName);
  client = conn.client;
  db = conn.db;
  await ensureIndexes(db);
  app = createApp({ config, client, db, clock: () => FIXED_NOW });
});

test.after(async () => {
  if (client) await client.close();
  if (replset) await replset.stop();
  if (tempBackupDir) await fs.rm(tempBackupDir, { recursive: true, force: true });
});

async function authPhone(phone, deviceId, { isLogin = false } = {}) {
  const endpoint = isLogin ? '/api/v1/auth/login' : '/api/v1/auth/register';
  const res = await request(app)
    .post(endpoint)
    .send({ phone, password: 'HisabiUser#2026', deviceId, deviceLabel: 'Test Phone' });
  assert.equal(res.status, 200);
  return res.body;
}

test('T29: production config validates secrets/Mongo URI & password auth enforces lockout and duplicate checks', async () => {
  assert.throws(
    () =>
      loadConfig({
        NODE_ENV: 'production',
        MONGODB_URI: 'mongodb://127.0.0.1:27017/hisabi',
        JWT_ACCESS_SECRET: 'a'.repeat(40),
        JWT_REFRESH_SECRET: 'b'.repeat(40),
        BACKUP_ENCRYPTION_KEY: 'c'.repeat(40),
      }),
    /PRODUCTION_CONFIG_ERROR/
  );

  // Valid production config boots without any OTP provider
  const prodCfg = loadConfig({
    NODE_ENV: 'production',
    MONGODB_URI: 'mongodb+srv://user:pass@cluster.mongodb.net/hisabi',
    JWT_ACCESS_SECRET: 'a'.repeat(40),
    JWT_REFRESH_SECRET: 'b'.repeat(40),
    BACKUP_ENCRYPTION_KEY: 'c'.repeat(40),
  });
  assert.equal(prodCfg.isProd, true);

  const regRes = await request(app)
    .post('/api/v1/auth/register')
    .send({ phone: '9876543210', password: 'StrongPassword1', deviceId: 'dev_t29_phone1' });
  assert.equal(regRes.status, 200);

  // Duplicate register fails with 409
  const dupRes = await request(app)
    .post('/api/v1/auth/register')
    .send({ phone: '9876543210', password: 'StrongPassword1', deviceId: 'dev_t29_phone1' });
  assert.equal(dupRes.status, 409);
  assert.equal(dupRes.body.error.code, 'ACCOUNT_EXISTS');

  // Wrong password fails with 401 and triggers lockout after 3 failures
  for (let i = 0; i < 2; i += 1) {
    const bad = await request(app)
      .post('/api/v1/auth/login')
      .send({ phone: '9876543210', password: 'WrongPassword', deviceId: 'dev_t29_phone1' });
    assert.equal(bad.status, 401);
    assert.equal(bad.body.error.code, 'INVALID_CREDENTIALS');
  }
  const locked = await request(app)
    .post('/api/v1/auth/login')
    .send({ phone: '9876543210', password: 'WrongPassword', deviceId: 'dev_t29_phone1' });
  assert.equal(locked.status, 429);
  assert.equal(locked.body.error.code, 'RATE_LIMITED');
});

test('T03, T06, T07, T25, T22, T31: bind, push Ayush flow, idempotent retry, conflict, isolation, handover & backup drill', async () => {
  const owner1 = await authPhone('9811111111', 'dev_owner1_a');
  const owner2 = await authPhone('9822222222', 'dev_owner2_a');

  // Bind shop1 idempotently (T35)
  const bind1 = await request(app)
    .post('/api/v1/shops/bind')
    .set('Authorization', `Bearer ${owner1.accessToken}`)
    .send({
      shopId: 'shop_gupta_01',
      displayName: 'Gupta General Store',
      ownerName: 'Ramesh Gupta',
      createdUtc: FIXED_NOW.toISOString(),
    });
  assert.equal(bind1.status, 200);

  const bindRetry = await request(app)
    .post('/api/v1/shops/bind')
    .set('Authorization', `Bearer ${owner1.accessToken}`)
    .send({
      shopId: 'shop_gupta_01',
      displayName: 'Gupta General Store',
      createdUtc: FIXED_NOW.toISOString(),
    });
  assert.equal(bindRetry.status, 200);
  assert.equal(bindRetry.body.status, 'existing');

  // Attempting to bind a second different shop on owner1 fails cleanly with SHOP_ALREADY_BOUND_OTHER
  const bindSecond = await request(app)
    .post('/api/v1/shops/bind')
    .set('Authorization', `Bearer ${owner1.accessToken}`)
    .send({
      shopId: 'shop_other_02',
      displayName: 'Other Store',
      createdUtc: FIXED_NOW.toISOString(),
    });
  assert.equal(bindSecond.status, 409);
  assert.equal(bindSecond.body.error.code, 'SHOP_ALREADY_BOUND_OTHER');

  // Push customer Ayush + 5 credits (23, 45, 77, 33, 45) + payment 100
  const ops = [
    {
      opId: 'op_cust_ayush',
      localSeq: 1,
      type: 'customer.create',
      schemaVersion: 1,
      recordedAt: FIXED_NOW.toISOString(),
      body: {
        customerId: 'cust_ayush',
        name: 'Ayush Gupta',
        hint: 'Gali 2',
        localRef: '#001',
      },
    },
    ...[2300, 4500, 7700, 3300, 4500].map((paise, idx) => ({
      opId: `op_cr_${idx + 1}`,
      localSeq: idx + 2,
      type: 'ledger.credit',
      schemaVersion: 1,
      baseCustomerVersion: idx + 1,
      recordedAt: FIXED_NOW.toISOString(),
      body: {
        entryId: `ent_cr_${idx + 1}`,
        customerId: 'cust_ayush',
        amountPaise: String(paise),
        businessDay: `2026-12-${12 + idx}`,
        note: idx === 0 ? 'Biscuit' : undefined,
      },
    })),
    {
      opId: 'op_pm_1',
      localSeq: 7,
      type: 'ledger.payment',
      schemaVersion: 1,
      baseCustomerVersion: 6,
      recordedAt: FIXED_NOW.toISOString(),
      body: {
        entryId: 'ent_pm_1',
        customerId: 'cust_ayush',
        amountPaise: '10000',
        businessDay: '2026-12-17',
        mode: 'cash',
      },
    },
  ];

  const pushRes = await request(app)
    .post('/api/v1/shops/shop_gupta_01/sync/push')
    .set('Authorization', `Bearer ${owner1.accessToken}`)
    .send({ schemaVersion: 1, writerGeneration: 1, operations: ops });
  assert.equal(pushRes.status, 200);
  assert.equal(pushRes.body.blocked, null);
  assert.equal(pushRes.body.receipts.length, 7);
  assert.equal(pushRes.body.receipts[6].balancePaise, '12300');

  // T06: Idempotent retry returns exact same receipt without duplicate money
  const retryPush = await request(app)
    .post('/api/v1/shops/shop_gupta_01/sync/push')
    .set('Authorization', `Bearer ${owner1.accessToken}`)
    .send({ schemaVersion: 1, writerGeneration: 1, operations: [ops[6]] });
  assert.equal(retryPush.status, 200);
  assert.equal(retryPush.body.receipts[0].balancePaise, '12300');
  assert.equal(retryPush.body.headRevision, '7');

  // T07: Same opId with different payload -> IDEMPOTENCY_CONFLICT
  const conflictOp = {
    ...ops[6],
    body: { ...ops[6].body, amountPaise: '5000' },
  };
  const conflictRes = await request(app)
    .post('/api/v1/shops/shop_gupta_01/sync/push')
    .set('Authorization', `Bearer ${owner1.accessToken}`)
    .send({ schemaVersion: 1, writerGeneration: 1, operations: [conflictOp] });
  assert.equal(conflictRes.status, 200);
  assert.equal(conflictRes.body.blocked.code, 'IDEMPOTENCY_CONFLICT');

  // T25: Owner2 cannot read shop1 integrity, customers, operations, or restore
  const unauthCust = await request(app)
    .get('/api/v1/shops/shop_gupta_01/customers')
    .set('Authorization', `Bearer ${owner2.accessToken}`);
  assert.equal(unauthCust.status, 403);

  const unauthRestore = await request(app)
    .post('/api/v1/shops/shop_gupta_01/restore/start')
    .set('Authorization', `Bearer ${owner2.accessToken}`);
  assert.equal(unauthRestore.status, 403);

  // Pull & integrity check
  const pullRes = await request(app)
    .get('/api/v1/shops/shop_gupta_01/sync/pull?after=0&limit=10')
    .set('Authorization', `Bearer ${owner1.accessToken}`);
  assert.equal(pullRes.status, 200);
  assert.equal(pullRes.body.changes.length, 7);
  assert.equal(pullRes.body.headRevision, '7');

  const intRes = await request(app)
    .get('/api/v1/shops/shop_gupta_01/integrity')
    .set('Authorization', `Bearer ${owner1.accessToken}`);
  assert.equal(intRes.status, 200);
  assert.equal(intRes.body.totalOutstandingPaise, '12300');

  // T22: Handover to new phone revokes old writer
  const newPhone = await authPhone('9811111111', 'dev_owner1_b', { isLogin: true });
  const prep = await request(app)
    .post('/api/v1/shops/shop_gupta_01/devices/prepare')
    .set('Authorization', `Bearer ${newPhone.accessToken}`)
    .send({ targetDeviceId: 'dev_owner1_b', mode: 'planned' });
  assert.equal(prep.status, 200);

  const act = await request(app)
    .post('/api/v1/shops/shop_gupta_01/devices/activate')
    .set('Authorization', `Bearer ${newPhone.accessToken}`)
    .send({ handoverId: prep.body.handoverId });
  assert.equal(act.status, 200);
  assert.equal(act.body.writerGeneration, 2);

  // Old device session was revoked -> 401 REAUTH_REQUIRED
  const oldDevicePush = await request(app)
    .post('/api/v1/shops/shop_gupta_01/sync/push')
    .set('Authorization', `Bearer ${owner1.accessToken}`)
    .send({
      schemaVersion: 1,
      writerGeneration: 1,
      operations: [
        {
          opId: 'op_stale_old',
          localSeq: 8,
          type: 'ledger.credit',
          schemaVersion: 1,
          recordedAt: FIXED_NOW.toISOString(),
          body: { entryId: 'ent_stale', customerId: 'cust_ayush', amountPaise: '100', businessDay: '2026-12-17' },
        },
      ],
    });
  assert.equal(oldDevicePush.status, 401);

  // Server backup + restore drill (T31 / M5)
  const manifest = await runEncryptedServerBackup({
    db,
    backupDir: config.backupDir,
    encryptionSecret: config.backupEncryptionKey,
    clock: () => FIXED_NOW,
  });
  assert.equal(manifest.status, 'checksum_verified');

  // Wrong key fails decrypt
  const rawArchive = await fs.readFile(manifest.backupPath);
  assert.throws(
    () => decryptBackupPayload(rawArchive, 'wrong-key-should-fail-immediately'),
    (err) => err.code === 'RESTORE_MISMATCH'
  );

  const drill = await verifyAndDrillBackup({
    db,
    backupId: manifest.backupId,
    encryptionSecret: config.backupEncryptionKey,
    clock: () => FIXED_NOW,
  });
  assert.equal(drill.status, 'restore_tested');

  // Restore manifest & chunks on new phone
  const rstStart = await request(app)
    .post('/api/v1/shops/shop_gupta_01/restore/start')
    .set('Authorization', `Bearer ${newPhone.accessToken}`);
  assert.equal(rstStart.status, 200);
  assert.equal(rstStart.body.manifest.totalOutstandingPaise, '12300');

  const rstCust = await request(app)
    .get(`/api/v1/shops/shop_gupta_01/restore/${rstStart.body.jobId}/chunks?kind=customers`)
    .set('Authorization', `Bearer ${newPhone.accessToken}`);
  assert.equal(rstCust.status, 200);
  assert.equal(rstCust.body.items.length, 1);

  const rstEvents = await request(app)
    .get(`/api/v1/shops/shop_gupta_01/restore/${rstStart.body.jobId}/chunks?kind=ledgerEvents`)
    .set('Authorization', `Bearer ${newPhone.accessToken}`);
  assert.equal(rstEvents.status, 200);
  assert.equal(rstEvents.body.items.length, 6);

  // Refresh token replay detection revokes token family
  const ref1 = await request(app)
    .post('/api/v1/auth/refresh')
    .send({ refreshToken: newPhone.refreshToken });
  assert.equal(ref1.status, 200);

  const refReplay = await request(app)
    .post('/api/v1/auth/refresh')
    .send({ refreshToken: newPhone.refreshToken });
  assert.equal(refReplay.status, 401);
  assert.equal(refReplay.body.error.code, 'REAUTH_REQUIRED');

  const afterReplayUse = await request(app)
    .get('/api/v1/me/shops')
    .set('Authorization', `Bearer ${ref1.body.accessToken}`);
  assert.equal(afterReplayUse.status, 401);
});
