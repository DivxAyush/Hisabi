import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const serverRoot = path.resolve(__dirname, '../..');
const repoRoot = path.resolve(serverRoot, '..');

// Load server/.env first, then fallback to root .env for any missing keys.
const serverEnvPath = path.join(serverRoot, '.env');
const rootEnvPath = path.join(repoRoot, '.env');

if (fs.existsSync(serverEnvPath)) {
  dotenv.config({ path: serverEnvPath });
}
if (fs.existsSync(rootEnvPath)) {
  dotenv.config({ path: rootEnvPath, override: false });
}

export function loadConfig(overrides = {}) {
  const env = { ...process.env, ...overrides };
  const nodeEnv = env.NODE_ENV || 'development';
  const isProd = nodeEnv === 'production';

  const port = Number.parseInt(env.PORT || '4000', 10);
  const host = env.HOST || '0.0.0.0';
  const mongoUri = env.MONGODB_URI || '';
  const mongoDbName = env.MONGODB_DB_NAME || 'hisabi';

  const jwtAccessSecret = env.JWT_ACCESS_SECRET || '';
  const jwtRefreshSecret = env.JWT_REFRESH_SECRET || '';
  const accessTokenTtlSec = Number.parseInt(env.ACCESS_TOKEN_TTL_SEC || '900', 10);
  const refreshTokenTtlSec = Number.parseInt(env.REFRESH_TOKEN_TTL_SEC || '2592000', 10);

  const authMaxFailedAttempts = Number.parseInt(env.AUTH_MAX_FAILED_ATTEMPTS || '5', 10);
  const authLockoutSec = Number.parseInt(env.AUTH_LOCKOUT_SEC || '300', 10);

  const corsOrigin = env.CORS_ORIGIN || '*';
  const maxBodyBytes = Number.parseInt(env.MAX_BODY_BYTES || '1048576', 10);

  const backupDir = path.resolve(serverRoot, env.BACKUP_DIR || './backups');
  const backupEncryptionKey = env.BACKUP_ENCRYPTION_KEY || '';
  const backupRetentionDaily = Number.parseInt(env.BACKUP_RETENTION_DAILY || '30', 10);
  const backupRetentionMonthly = Number.parseInt(env.BACKUP_RETENTION_MONTHLY || '12', 10);

  if (isProd) {
    if (!mongoUri || mongoUri.includes('127.0.0.1')) {
      throw new Error('PRODUCTION_CONFIG_ERROR: MONGODB_URI must point to production MongoDB Atlas.');
    }
    if (!jwtAccessSecret || jwtAccessSecret.includes('change-me') || jwtAccessSecret.length < 32) {
      throw new Error('PRODUCTION_CONFIG_ERROR: JWT_ACCESS_SECRET must be >= 32 chars and non-default.');
    }
    if (!jwtRefreshSecret || jwtRefreshSecret.includes('change-me') || jwtRefreshSecret.length < 32) {
      throw new Error('PRODUCTION_CONFIG_ERROR: JWT_REFRESH_SECRET must be >= 32 chars and non-default.');
    }
    if (!backupEncryptionKey || backupEncryptionKey.includes('change-me') || backupEncryptionKey.length < 32) {
      throw new Error('PRODUCTION_CONFIG_ERROR: BACKUP_ENCRYPTION_KEY must be >= 32 chars in production.');
    }
  }

  return {
    nodeEnv,
    isProd,
    port,
    host,
    mongoUri,
    mongoDbName,
    jwtAccessSecret,
    jwtRefreshSecret,
    accessTokenTtlSec,
    refreshTokenTtlSec,
    authMaxFailedAttempts,
    authLockoutSec,
    corsOrigin,
    maxBodyBytes,
    backupDir,
    backupEncryptionKey,
    backupRetentionDaily,
    backupRetentionMonthly,
  };
}
