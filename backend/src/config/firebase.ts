import fs from 'fs';
import admin from 'firebase-admin';
import { env } from './env';
import { logger } from './logger';

let app: admin.app.App | null = null;
let initialized = false;

/**
 * Lazily initialise the Firebase Admin SDK.
 * Returns `null` when no credentials are configured so the rest of the app
 * keeps working (push notifications simply become no-ops in that case).
 */
export function getFirebaseApp(): admin.app.App | null {
  if (initialized) return app;
  initialized = true;

  try {
    let credentialJson: admin.ServiceAccount | null = null;

    if (env.FIREBASE_SERVICE_ACCOUNT_JSON) {
      credentialJson = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT_JSON);
    } else if (
      env.FIREBASE_SERVICE_ACCOUNT_PATH &&
      fs.existsSync(env.FIREBASE_SERVICE_ACCOUNT_PATH)
    ) {
      credentialJson = JSON.parse(
        fs.readFileSync(env.FIREBASE_SERVICE_ACCOUNT_PATH, 'utf-8'),
      );
    }

    if (!credentialJson) {
      logger.warn(
        'Firebase service account not configured — push notifications & token verification are disabled.',
      );
      app = null;
      return app;
    }

    app = admin.initializeApp({
      credential: admin.credential.cert(credentialJson),
      projectId: env.FIREBASE_PROJECT_ID || undefined,
    });
    logger.info('🔥 Firebase Admin initialised');
    return app;
  } catch (err) {
    logger.error('Failed to initialise Firebase Admin:', (err as Error).message);
    app = null;
    return app;
  }
}

export function isFirebaseEnabled(): boolean {
  return getFirebaseApp() !== null;
}

export { admin };
