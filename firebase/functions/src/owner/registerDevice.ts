import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { sha256Hex } from '../lib/crypto.js';
import { devicesToEvict, refuseRemovedDevice, sweepTwins } from '../lib/devices.js';
import type { DeviceDoc } from '../lib/docs.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, ms, refs, ts } from '../lib/store.js';

/** The id of a device from an app that sends no `deviceId` (before W6): a hash of its token. */
export function deviceId(fcmToken: string): string {
  return sha256Hex(`device:${fcmToken}`).slice(0, 32);
}

/**
 * Registers (or refreshes) one of her devices (D345): one document per app install, with its push token, its model and
 * when it was first and last seen; the app calls it at launch and at most once a day on foreground, so "last used" in
 * her device list stays true. A device she removed answers DEVICE_REMOVED. The token and the install leave every other
 * document they were kept in, in any account (ENTRY-ACCOUNT-07, SEC-16), and an account keeps at most 10 devices: an
 * 11th replaces the one seen longest ago.
 */
export const registerDevice = defineUseCase({
  name: 'registerDevice',
  access: 'owner',
  ...contract.registerDevice,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const id = input.deviceId ?? deviceId(input.fcmToken);
    await refuseRemovedDevice(deps, uid, id);
    const r = refs(deps.db);
    const now = deps.now();
    const [existing, all] = await Promise.all([r.device(uid, id).get(), r.devices(uid).get()]);
    const before = dataOf<DeviceDoc>(existing);
    const doc: DeviceDoc = {
      fcmToken: input.fcmToken,
      platform: input.platform,
      ...(input.locale ? { locale: input.locale } : {}),
      deviceId: id,
      ...(input.model ? { model: input.model } : before?.model ? { model: before.model } : {}),
      firstSeenAt: before?.firstSeenAt ?? ts(now),
      lastSeenAt: ts(now)
    };
    await r.device(uid, id).set(doc);
    const moved = await sweepTwins(deps, r.device(uid, id).path, input.fcmToken, id);
    // Twins of this device were just deleted; only the others count toward the cap.
    const others = all.docs
      .filter((found) => found.id !== id && (found.data() as DeviceDoc).fcmToken !== input.fcmToken)
      .map((found) => ({ id: found.id, lastSeenAt: ms((found.data() as DeviceDoc).lastSeenAt) }));
    const evicted = devicesToEvict(others);
    await Promise.all(evicted.map((other) => r.device(uid, other).delete()));
    if (moved > 0 || evicted.length > 0) deps.log.info('device.swept', { uid, count: moved + evicted.length });
    return { ok: true as const };
  }
});
