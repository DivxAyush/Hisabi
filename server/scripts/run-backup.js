import { loadConfig } from '../src/config/env.js';
import { connectMongo } from '../src/db/mongo.js';
import { runEncryptedServerBackup } from '../src/modules/backup/backup.service.js';

const config = loadConfig();
const { client, db } = await connectMongo(config.mongoUri, config.mongoDbName);
try {
  const manifest = await runEncryptedServerBackup({
    db,
    backupDir: config.backupDir,
    encryptionSecret: config.backupEncryptionKey,
  });
  console.log(JSON.stringify({ ok: true, backupId: manifest.backupId, status: manifest.status }));
} finally {
  await client.close();
}
