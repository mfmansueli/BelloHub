import { beforeEach, describe, expect, it } from 'vitest';

import { runCleanup } from '../../src/jobs/cleanup.js';
import type { DeviceDoc } from '../../src/lib/docs.js';
import { ms, refs, ts } from '../../src/lib/store.js';
import { publishProfile } from '../../src/owner/publishProfile.js';
import { registerDevice } from '../../src/owner/registerDevice.js';
import { removeDevice } from '../../src/owner/removeDevice.js';
import { unregisterDevice } from '../../src/owner/unregisterDevice.js';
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
const DAY = 86_400_000;
const uuid = (n: number): string => `00000000-0000-4000-8000-${String(n).padStart(12, '0')}`;
const fcm = (n: number): string => `fcm-${String(n).padStart(4, '0')}-${'t'.repeat(40)}`;
const register = (n: number, who = ownerContext(pro.uid), model = 'iPhone16,1') =>
  env.call(registerDevice, { fcmToken: fcm(n), platform: 'ios', deviceId: uuid(n), model }, who);
const devicesOf = async (uid: string): Promise<DeviceDoc[]> => (await refs(env.deps.db).devices(uid).get()).docs.map((doc) => doc.data() as DeviceDoc);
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

describe('her devices (D345, SEC-16)', () => {
  it('keeps one document per install with its model, first and last seen; a new token updates the same install', async () => {
    await register(1);
    env.clock.advance(DAY);
    await env.call(registerDevice, { fcmToken: fcm(99), platform: 'ios', deviceId: uuid(1) }, ownerContext(pro.uid));
    const [device] = await devicesOf(pro.uid);
    expect(await devicesOf(pro.uid)).toHaveLength(1);
    expect(device).toMatchObject({ deviceId: uuid(1), model: 'iPhone16,1', fcmToken: fcm(99) });
    expect(ms(device!.lastSeenAt) - ms(device!.firstSeenAt)).toBe(DAY);
  });

  it('moves a device id or a token out of every other account, and drops the twin an app without deviceId left', async () => {
    const other = await seedProfessional(env, { uid: 'pro-other', slug: 'other-pro' });
    await env.call(registerDevice, { fcmToken: fcm(1), platform: 'ios' }, ownerContext(pro.uid));
    await register(1);
    expect((await devicesOf(pro.uid)).map((device) => device.deviceId)).toEqual([uuid(1)]);
    await env.call(registerDevice, { fcmToken: fcm(2), platform: 'ios', deviceId: uuid(1) }, ownerContext(other.uid));
    expect(await devicesOf(pro.uid)).toEqual([]);
    expect((await devicesOf(other.uid)).map((device) => device.fcmToken)).toEqual([fcm(2)]);
  });

  it('keeps at most 10 devices: an 11th replaces the one seen longest ago', async () => {
    for (let n = 1; n <= 10; n += 1) {
      await register(n);
      env.clock.advance(60_000);
    }
    await register(1); // seen again: device 2 is now the oldest
    env.clock.advance(60_000);
    await register(11);
    const ids = (await devicesOf(pro.uid)).map((device) => device.deviceId).sort();
    expect(ids).toHaveLength(10);
    expect(ids).toContain(uuid(1));
    expect(ids).toContain(uuid(11));
    expect(ids).not.toContain(uuid(2));
  });

  it('refuses a model that is not an Apple identifier, so no words reach her approval sheet', async () => {
    expect(await codeOf(register(1, ownerContext(pro.uid), 'Approve me now'))).toBe('INVALID_ARGUMENT');
    expect(await codeOf(register(1, ownerContext(pro.uid), 'iPad13,4'))).toBe('ok');
    expect(await codeOf(register(2, ownerContext(pro.uid), 'arm64'))).toBe('ok');
  });

  it('removes a device: no more pushes, its next registration answers DEVICE_REMOVED, a new id comes back', async () => {
    await register(1);
    await register(2);
    expect(await env.call(removeDevice, { deviceId: uuid(2) }, ownerContext(pro.uid))).toEqual({ ok: true });
    expect((await devicesOf(pro.uid)).map((device) => device.deviceId)).toEqual([uuid(1)]);
    expect(await codeOf(register(2))).toBe('DEVICE_REMOVED');
    expect(await codeOf(env.call(registerDevice, { fcmToken: fcm(2), platform: 'ios', deviceId: uuid(3) }, ownerContext(pro.uid)))).toBe('ok');
    // A retry of the removal is still ok.
    expect(await env.call(removeDevice, { deviceId: uuid(2) }, ownerContext(pro.uid))).toEqual({ ok: true });
  });

  it('forgets a removed device after 365 days, through the cleanup job', async () => {
    await register(2);
    await env.call(removeDevice, { deviceId: uuid(2) }, ownerContext(pro.uid));
    await runCleanup(env.deps, env.clock.now() + 364 * DAY);
    expect(await codeOf(register(2))).toBe('DEVICE_REMOVED');
    const report = await runCleanup(env.deps, env.clock.now() + 366 * DAY);
    expect(report.devices).toBe(1);
    expect(await codeOf(register(2))).toBe('ok');
  });

  it('signs a device out by its token, whatever id it was kept under', async () => {
    await register(1);
    await refs(env.deps.db).device(pro.uid, 'legacy').set({ fcmToken: fcm(1), platform: 'ios', deviceId: 'legacy', firstSeenAt: ts(0), lastSeenAt: ts(0) });
    await env.call(unregisterDevice, { fcmToken: fcm(1) }, ownerContext(pro.uid));
    expect(await devicesOf(pro.uid)).toEqual([]);
  });
});
