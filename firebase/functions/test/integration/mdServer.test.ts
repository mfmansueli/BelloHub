import { beforeEach, describe, expect, it } from 'vitest';

import { publishProfile } from '../../src/owner/publishProfile.js';
import { updateInboxKey } from '../../src/owner/updateInboxKey.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { mariaProfile, newInboxKey, ownerContext, seedProfessional } from '../support/seed.js';
import type { Professional } from '../support/seed.js';

// W1 lane 2, the server part of multi-device step 6 (D340-D347) with SEC-07 and SEC-16 folded in: each test pins one rule.

const env = createTestEnv();
let pro: Professional;
const MINUTE = 60_000;
/** Her session, signed in `minutesAgo` minutes before the call (SEC-07 reads `auth_time`). */
const signedIn = (minutesAgo: number) => ({ ...ownerContext(pro.uid), authTime: env.clock.now() - minutesAgo * MINUTE });
const codeOf = async (promise: Promise<unknown>): Promise<string> => promise.then(() => 'ok', (error: unknown) => (error as { code: string }).code);

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.push.calls.length = 0;
  pro = await seedProfessional(env);
});

describe('SEC-07 (D347): a key change needs a recent sign-in', () => {
  it('refuses updateInboxKey from a sign-in older than 5 minutes, and takes it from a fresh one', async () => {
    const next = newInboxKey();
    expect(await codeOf(env.call(updateInboxKey, { inboxKey: next, compromised: true }, signedIn(6)))).toBe('RECENT_SIGN_IN_REQUIRED');
    expect(await codeOf(env.call(updateInboxKey, { inboxKey: next, compromised: true }, { uid: pro.uid }))).toBe('ok');
    expect(await codeOf(env.call(updateInboxKey, { inboxKey: newInboxKey() }, signedIn(4)))).toBe('ok');
  });

  it('refuses another key through publishProfile from an old sign-in, but republishes the current key', async () => {
    expect(await codeOf(env.call(publishProfile, { profile: mariaProfile(pro.inboxKey) }, signedIn(60)))).toBe('ok');
    const other = newInboxKey();
    expect(await codeOf(env.call(publishProfile, { profile: mariaProfile(other) }, signedIn(60)))).toBe('RECENT_SIGN_IN_REQUIRED');
    expect(await codeOf(env.call(publishProfile, { profile: mariaProfile(other) }, signedIn(1)))).toBe('ok');
  });

  it('lets the first key of an account in without a new sign-in', async () => {
    const fresh = await seedProfessional(env, { uid: 'pro-new', slug: 'nova' });
    expect(fresh.inboxKey.keyId).toBeTruthy();
  });
});
