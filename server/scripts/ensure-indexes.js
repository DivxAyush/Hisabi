import { loadConfig } from '../src/config/env.js';
import { connectMongo, ensureIndexes } from '../src/db/mongo.js';

const config = loadConfig();
const { client, db } = await connectMongo(config.mongoUri, config.mongoDbName);
try {
  await ensureIndexes(db);
  console.log('Indexes ensured successfully.');
} finally {
  await client.close();
}
