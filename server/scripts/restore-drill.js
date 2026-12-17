import { loadConfig } from '../src/config/env.js';
import { connectMongo } from '../src/db/mongo.js';
import { verifyAndDrillBackup } from '../src/modules/backup/backup.service.js';

const config = loadConfig();
const { client, db } = await connectMongo(config.mongoUri, config.mongoDbName);
try {
  const latest = await db.collection('backupManifests').findOne({}, { sort: { createdAt: -1 } });
  if (!latest) {
    console.error('No backup manifest found to drill.');
    process.exitCode = 1;
  } else {
    const res = await verifyAndDrillBackup({
      db,
      backupId: latest.backupId,
      encryptionSecret: config.backupEncryptionKey,
    });
    console.log(JSON.stringify({ ok: true, ...res }));
  }
} finally {
  await client.close();
}
