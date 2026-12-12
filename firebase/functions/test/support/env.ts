import { getAuth } from 'firebase-admin/auth';

import type { Deps } from '../../src/app/Deps.js';
import type { AnyUseCase } from '../../src/app/UseCase.js';
import { invokeUseCase } from '../../src/http/invoke.js';
import { GcsBlobStore } from '../../src/lib/blobs.js';
import { createLogger, MemoryLogSink } from '../../src/lib/log.js';
import { systemRandom } from '../../src/lib/random.js';
import { rateKeyOfIp } from '../../src/lib/clientIp.js';
import { keyedHash } from '../../src/lib/crypto.js';
import { ProviderClientMessenger } from '../../src/messaging/ProviderClientMessenger.js';
import { adminApp, clearAuth, clearFirestore, STORAGE_BUCKET, testFirestore } from './emulator.js';
import {
  FakeAppleTokenRevoker,
  FakeAppStoreVerifier,
  FakeEmailProvider,
  FakePhoneVerifier,
  FakePushSender,
  FakeWhatsAppProvider,
  TestClock
} from './fakes.js';

/** Thursday 2026-10-01, 12:00 in Sao Paulo (15:00 UTC): the same "today" as the iOS tests (`TestClock.now`). */
export const NOW = Date.UTC(2026, 9, 1, 15, 0);
export const PEPPER = 'test-pepper-not-a-secret';

export interface TestEnv {
  deps: Deps;
  clock: TestClock;
  mail: FakeEmailProvider;
  whatsapp: FakeWhatsAppProvider;
  push: FakePushSender;
  phone: FakePhoneVerifier;
  apple: FakeAppleTokenRevoker;
  appStore: FakeAppStoreVerifier;
  logs: MemoryLogSink;
  /** Runs a use case through the same gate the deployed function uses (access, strict input, output schema). */
  call(
    useCase: AnyUseCase,
    data: unknown,
    who?: { uid?: string; authPhone?: string; ip?: string; appCheck?: boolean; authTime?: number; signInProvider?: string }
  ): Promise<unknown>;
  /** SEC-18: forget which uids were signed up (after the Auth emulator was cleared or a user deleted). */
  forgetSignUps(): void;
  /** An "ID token" for a phone that just signed in by SMS. */
  phoneToken(phoneE164: string): string;
}

export function createTestEnv(overrides: { whatsAppAutomation?: boolean; enforceAppCheck?: boolean } = {}): TestEnv {
  const clock = new TestClock(NOW);
  const mail = new FakeEmailProvider();
  const whatsapp = new FakeWhatsAppProvider();
  const push = new FakePushSender();
  const phone = new FakePhoneVerifier();
  const apple = new FakeAppleTokenRevoker();
  const appStore = new FakeAppStoreVerifier();
  const logs = new MemoryLogSink();
  whatsapp.enabled = overrides.whatsAppAutomation ?? false;

  const deps: Deps = {
    db: testFirestore(),
    auth: getAuth(adminApp()),
    blobs: new GcsBlobStore(STORAGE_BUCKET, adminApp()),
    now: clock.now,
    random: systemRandom,
    pepper: PEPPER,
    settings: {
      webBaseUrl: 'https://bellohub.test',
      whatsAppAutomation: overrides.whatsAppAutomation ?? false,
      enforceAppCheck: overrides.enforceAppCheck ?? false,
      fixedEmailCode: undefined,
      emulator: true,
      validateOutputs: true,
      trustedProxyHops: 1,
      emailDailyBudget: 100,
      planProductIds: ['com.bellohub.pro.monthly', 'com.bellohub.pro.yearly']
    },
    messenger: new ProviderClientMessenger(mail, whatsapp, true),
    push,
    phoneVerifier: phone,
    appleRevoker: apple,
    appStore,
    log: createLogger(logs)
  };

  // SEC-18: an owner call only makes an account for a uid that exists in Auth, as in production, so every uid a test
  // calls with is signed up first (once per uid until the emulators are reset).
  const signedUp = new Set<string>();
  const signUp = async (uid: string | undefined): Promise<void> => {
    if (uid === undefined || signedUp.has(uid)) return;
    try {
      await deps.auth.createUser({ uid });
    } catch (error) {
      if ((error as { code?: unknown }).code !== 'auth/uid-already-exists') throw error;
    }
    signedUp.add(uid);
  };

  return {
    deps,
    clock,
    mail,
    whatsapp,
    push,
    phone,
    apple,
    appStore,
    logs,
    forgetSignUps: () => {
      signedUp.clear();
    },
    call: async (useCase, data, who = {}) => {
      await signUp(who.uid);
      return invokeUseCase(deps, useCase, {
        data,
        uid: who.uid,
        authPhone: who.authPhone,
        // SEC-07: an owner call signed in just now unless the test says when (an older sign-in).
        authTime: who.uid ? (who.authTime ?? clock.now()) : undefined,
        signInProvider: who.uid ? (who.signInProvider ?? 'apple.com') : undefined,
        appCheck: who.appCheck ?? true,
        // As production keys it (lib/clientIp.ts, SEC-02): an IPv6 address by its /64.
        ipHash: keyedHash(PEPPER, 'ip', rateKeyOfIp(who.ip ?? '203.0.113.7'))
      });
    },
    phoneToken: (phoneE164) => phone.verified(phoneE164, clock.now())
  };
}

/** Wipes the emulators; call in `beforeEach`. Storage has no "clear" endpoint, so it is emptied object by object on request. */
export async function resetEmulators(env: TestEnv, options: { storage?: boolean; auth?: boolean } = {}): Promise<void> {
  await clearFirestore();
  if (options.auth) await clearAuth();
  env.forgetSignUps();
  if (!options.storage) return;
  let page: string | undefined;
  do {
    const listed = await env.deps.blobs.list('', page);
    for (const path of listed.paths) await env.deps.blobs.delete(path);
    page = listed.next;
  } while (page);
}

/** The Storage objects of one sealed item (its name carries the ciphertext hash, so a test looks it up by prefix). */
export async function envelopeBlobs(env: TestEnv, uid: string, itemId: string): Promise<string[]> {
  return (await env.deps.blobs.list(`inbox/${uid}/${itemId}.`)).paths;
}
