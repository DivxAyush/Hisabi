import { MongoClient } from 'mongodb';

export async function connectMongo(uri, dbName) {
  const client = new MongoClient(uri, {
    serverSelectionTimeoutMS: 5000,
    connectTimeoutMS: 10000,
    socketTimeoutMS: 20000,
  });
  await client.connect();
  const db = client.db(dbName);
  return { client, db };
}

export async function ensureIndexes(db) {
  await Promise.all([
    db.collection('owners').createIndex({ ownerId: 1 }, { unique: true }),
    db.collection('owners').createIndex({ phoneSubjectHash: 1 }, { unique: true }),

    db.collection('otpChallenges').createIndex({ challengeId: 1 }, { unique: true }),
    db.collection('otpChallenges').createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0 }),
    db.collection('otpChallenges').createIndex({ phoneSubjectHash: 1, createdAt: -1 }),

    db.collection('devices').createIndex({ ownerId: 1, deviceId: 1 }, { unique: true }),

    db.collection('sessions').createIndex({ sessionId: 1 }, { unique: true }),
    db.collection('sessions').createIndex({ tokenFamilyId: 1 }),
    db.collection('sessions').createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0 }),

    db.collection('shops').createIndex({ shopId: 1 }, { unique: true }),
    db.collection('shops').createIndex({ ownerId: 1 }),

    db.collection('customers').createIndex({ shopId: 1, customerId: 1 }, { unique: true }),
    db.collection('customers').createIndex({ shopId: 1, normalizedName: 1 }),
    db.collection('customers').createIndex({ shopId: 1, lastRecordedUtc: -1 }),

    db.collection('operations').createIndex({ shopId: 1, opId: 1 }, { unique: true }),
    db.collection('operations').createIndex(
      { shopId: 1, writerGeneration: 1, localSeq: 1 },
      { unique: true }
    ),

    db.collection('ledgerEvents').createIndex({ shopId: 1, entryId: 1 }, { unique: true }),
    db.collection('ledgerEvents').createIndex({ shopId: 1, customerId: 1, businessDay: 1, originalSlot: 1 }),
    db.collection('ledgerEvents').createIndex(
      { shopId: 1, targetId: 1 },
      {
        unique: true,
        partialFilterExpression: { eventRole: 'reversal' },
        name: 'uniq_single_reversal_per_target',
      }
    ),

    db.collection('balances').createIndex({ shopId: 1, customerId: 1 }, { unique: true }),
    db.collection('effectiveEntries').createIndex({ shopId: 1, rootId: 1 }, { unique: true }),
    db.collection('openLots').createIndex({ shopId: 1, customerId: 1, sourceEntryId: 1 }, { unique: true }),
    db.collection('allocations').createIndex({ shopId: 1, paymentId: 1, sourceEntryId: 1 }, { unique: true }),
    db.collection('dailyTotals').createIndex({ shopId: 1, day: 1 }, { unique: true }),

    db.collection('changes').createIndex({ shopId: 1, revision: 1 }, { unique: true }),
    db.collection('reminderRules').createIndex({ shopId: 1, scopeKey: 1 }, { unique: true }),
    db.collection('backupManifests').createIndex({ backupId: 1 }, { unique: true }),
    db.collection('backupManifests').createIndex({ createdAt: -1 }),
    db.collection('recoveryAudit').createIndex({ shopId: 1, createdAt: -1 }),
    db.collection('restoreJobs').createIndex({ jobId: 1 }, { unique: true }),
    db.collection('restoreJobs').createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0 }),
    db.collection('handoverRequests').createIndex({ handoverId: 1 }, { unique: true }),
    db.collection('handoverRequests').createIndex({ shopId: 1, status: 1 }),
  ]);
}

export async function runInTransaction(client, fn) {
  const session = client.startSession();
  try {
    let result;
    await session.withTransaction(
      async () => {
        result = await fn(session);
      },
      {
        readPreference: 'primary',
        readConcern: { level: 'snapshot' },
        writeConcern: { w: 'majority', j: true },
      }
    );
    return result;
  } finally {
    await session.endSession();
  }
}
