import { getApp, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';

import { AppleSignInTokenRevoker } from '../auth/AppleSignInTokenRevoker.js';
import type { AppleTokenRevoker } from '../auth/AppleTokenRevoker.js';
import { FirebasePhoneVerifier } from '../auth/FirebasePhoneVerifier.js';
import { UnconfiguredAppleTokenRevoker } from '../auth/UnconfiguredAppleTokenRevoker.js';
import { AppleAppStoreVerifier } from '../billing/AppleAppStoreVerifier.js';
import type { AppStoreVerifier } from '../billing/AppStoreVerifier.js';
import { loadAppleRootCertificates } from '../billing/appleRootCertificates.js';
import { UnconfiguredAppStoreVerifier } from '../billing/UnconfiguredAppStoreVerifier.js';
import {
  APPLE_APP_ID,
  APPLE_ENVIRONMENT,
  APPLE_ROOT_CERTS_DIR,
  APPLE_SIGNIN_CLIENT_ID,
  APPLE_SIGNIN_KEY_ID,
  APPLE_SIGNIN_PRIVATE_KEY,
  APPLE_SIGNIN_TEAM_ID,
  EMAIL_API_KEY,
  EMAIL_FROM,
  EMAIL_REPLY_TO,
  ENFORCE_APP_CHECK,
  PHONE_HASH_PEPPER,
  PLAN_PRODUCT_IDS,
  TRUSTED_PROXY_HOPS,
  EMAIL_DAILY_BUDGET,
  WEB_BASE_URL,
  WHATSAPP_AUTOMATION
} from '../config/params.js';
import { GcsBlobStore } from '../lib/blobs.js';
import { CloudLogSink } from '../lib/cloudLogSink.js';
import { createLogger } from '../lib/log.js';
import type { Logger } from '../lib/log.js';
import { systemRandom } from '../lib/random.js';
import { DisabledEmailProvider } from '../messaging/DisabledEmailProvider.js';
import { DisabledWhatsAppProvider } from '../messaging/DisabledWhatsAppProvider.js';
import { EmulatorEmailProvider } from '../messaging/EmulatorEmailProvider.js';
import { ProviderClientMessenger } from '../messaging/ProviderClientMessenger.js';
import { ResendEmailProvider } from '../messaging/ResendEmailProvider.js';
import { EmulatorPushSender } from '../push/EmulatorPushSender.js';
import { FcmPushSender } from '../push/FcmPushSender.js';
import type { Deps } from './Deps.js';

/** The emulator test hook for email codes: every code is this (docs/11, API.md section 5.5). Never used outside it. */
export const EMULATOR_EMAIL_CODE = '123456';

let cached: Deps | undefined;

/**
 * Wires the real world: Admin SDK, Cloud Logging, FCM, and in the emulator the recording stand-ins. Built once per
 * instance. The email provider (H7), the Sign in with Apple revoker (H22) and the App Store verifier (H14) switch
 * themselves on from their parameters; WhatsApp stays manual in v1 (D68), so its provider is always the disabled one.
 */
export function createDeps(): Deps {
  if (cached) return cached;
  try {
    getApp();
  } catch {
    // Not initialized yet. (Other apps may exist, so the presence of any app is not the test.)
    initializeApp();
  }
  const db = getFirestore();
  try {
    // Optional fields are simply omitted from writes. Must run before the first use of `db`.
    db.settings({ ignoreUndefinedProperties: true });
  } catch {
    // Already configured by an earlier call in this process.
  }
  const emulator = process.env.FUNCTIONS_EMULATOR === 'true';
  const log = createLogger(new CloudLogSink());

  cached = {
    db,
    auth: getAuth(),
    blobs: new GcsBlobStore(),
    now: () => Date.now(),
    random: systemRandom,
    pepper: PHONE_HASH_PEPPER.value(),
    settings: {
      webBaseUrl: WEB_BASE_URL.value().replace(/\/+$/, ''),
      whatsAppAutomation: WHATSAPP_AUTOMATION.value(),
      enforceAppCheck: ENFORCE_APP_CHECK.value(),
      fixedEmailCode: emulator ? EMULATOR_EMAIL_CODE : undefined,
      emulator,
      validateOutputs: emulator,
      trustedProxyHops: Math.max(1, TRUSTED_PROXY_HOPS.value()),
      emailDailyBudget: Math.max(10, EMAIL_DAILY_BUDGET.value()),
      planProductIds: PLAN_PRODUCT_IDS.value()
        .split(',')
        .map((id) => id.trim())
        .filter((id) => id.length > 0)
    },
    messenger: emulator ? new ProviderClientMessenger(new EmulatorEmailProvider(db), new DisabledWhatsAppProvider(), true) : createMessenger(),
    push: emulator ? new EmulatorPushSender(db) : new FcmPushSender(),
    phoneVerifier: new FirebasePhoneVerifier(getAuth()),
    appleRevoker: createAppleRevoker(log),
    appStore: createAppStoreVerifier(),
    log
  };
  return cached;
}

/**
 * App Store verification for `syncPlan` and the server notifications (H14). Since D59 the plan is proven on her iPhone,
 * so no root certificate ships in `certs/apple/` and the verifier stays unconfigured on purpose (every server-side plan
 * reads `none`, which nothing gates on). Root certificates plus `APPLE_ENVIRONMENT` and `APPLE_APP_ID` switch it on.
 */
function createAppStoreVerifier(): AppStoreVerifier {
  const rootCertificates = loadAppleRootCertificates(APPLE_ROOT_CERTS_DIR.value());
  if (rootCertificates.length === 0) return new UnconfiguredAppStoreVerifier();
  const appAppleId = Number.parseInt(APPLE_APP_ID.value(), 10);
  return AppleAppStoreVerifier.create({
    bundleId: 'com.bellohub',
    environment: APPLE_ENVIRONMENT.value() === 'Production' ? 'Production' : 'Sandbox',
    appAppleId: Number.isFinite(appAppleId) ? appAppleId : undefined,
    rootCertificates
  });
}

/**
 * The Sign in with Apple revocation on account deletion (D44, docs/14 H22): on once `APPLE_SIGNIN_KEY_ID` and the
 * `APPLE_SIGNIN_PRIVATE_KEY` secret (the .p8 of a Sign in with Apple key) are set for the project; until then the
 * deletion answers `appleRevocation: "skipped"`.
 */
function createAppleRevoker(log: Logger): AppleTokenRevoker {
  const keyId = APPLE_SIGNIN_KEY_ID.value();
  const revoker = keyId
    ? AppleSignInTokenRevoker.ifConfigured(
        { teamId: APPLE_SIGNIN_TEAM_ID, clientId: APPLE_SIGNIN_CLIENT_ID, keyId, privateKeyPem: APPLE_SIGNIN_PRIVATE_KEY.value() },
        undefined,
        log
      )
    : undefined;
  return revoker ?? new UnconfiguredAppleTokenRevoker();
}

/**
 * Transactional e-mail (H7, Resend EU, D77 free plan): on where `EMAIL_FROM` and the `EMAIL_API_KEY` secret are set
 * (the dev project has them); without them no e-mail goes out (`DisabledEmailProvider`) and the code step answers
 * `NOT_CONFIGURED`.
 */
function createMessenger(): ProviderClientMessenger {
  const from = EMAIL_FROM.value();
  const email = from
    ? ResendEmailProvider.ifConfigured({ apiKey: EMAIL_API_KEY.value(), from, replyTo: EMAIL_REPLY_TO.value() })
    : undefined;
  return new ProviderClientMessenger(email ?? new DisabledEmailProvider(), new DisabledWhatsAppProvider(), email !== undefined);
}
