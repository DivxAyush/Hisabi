import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import { errorHandler, requestIdMiddleware } from './middleware/error.js';
import { createAuthRouter } from './modules/auth/auth.routes.js';
import { createShopsRouter } from './modules/shops/shops.routes.js';
import { createSyncRouter } from './modules/sync/sync.routes.js';
import { createDevicesRouter } from './modules/devices/devices.routes.js';
import { createBackupRouter } from './modules/backup/backup.routes.js';

export function createApp({ config, client, db, clock = () => new Date() }) {
  const app = express();

  app.disable('x-powered-by');
  app.use(helmet());
  app.use(
    cors({
      origin: config.corsOrigin === '*' ? true : config.corsOrigin.split(',').map((s) => s.trim()),
      credentials: false,
    })
  );
  app.use(requestIdMiddleware);
  app.use(express.json({ limit: config.maxBodyBytes }));

  const v1 = express.Router();

  v1.get('/health/live', (_req, res) => {
    res.json({ status: 'ok', service: 'hisabi-api' });
  });

  v1.get('/health/ready', async (_req, res) => {
    try {
      await db.command({ ping: 1 });
      res.json({ status: 'ready' });
    } catch {
      res.status(503).json({ status: 'unavailable' });
    }
  });

  v1.use('/auth', createAuthRouter({ config, db, clock }));
  v1.use('/', createShopsRouter({ config, client, db, clock }));
  v1.use('/', createSyncRouter({ config, client, db, clock }));
  v1.use('/', createDevicesRouter({ config, client, db, clock }));
  v1.use('/', createBackupRouter({ config, db, clock }));

  app.use('/api/v1', v1);
  app.use(errorHandler);

  return app;
}
