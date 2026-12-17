import { loadConfig } from './config/env.js';
import { connectMongo, ensureIndexes } from './db/mongo.js';
import { createApp } from './app.js';

async function main() {
  const config = loadConfig();
  if (!config.mongoUri) {
    throw new Error('MONGODB_URI is required. Set it in server/.env.');
  }

  const { client, db } = await connectMongo(config.mongoUri, config.mongoDbName);
  await ensureIndexes(db);

  const app = createApp({ config, client, db });
  const server = app.listen(config.port, config.host, () => {
    console.log(
      JSON.stringify({
        level: 'info',
        msg: 'Hisabi API listening',
        port: config.port,
        env: config.nodeEnv,
        otpProvider: config.otpProvider,
      })
    );
  });

  const shutdown = async () => {
    server.close(async () => {
      await client.close();
      process.exit(0);
    });
  };
  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

main().catch((err) => {
  console.error(JSON.stringify({ level: 'fatal', msg: err.message }));
  process.exit(1);
});
