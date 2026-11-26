import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { sha256Hex } from '../lib/crypto.js';
import type { DeviceDoc } from '../lib/docs.js';
import { C } from '../lib/docs.js';
import { consumeRate } from '../lib/rateLimit.js';
import { refs, ts } from '../lib/store.js';

export function deviceId(fcmToken: string): string {
  return sha256Hex(`device:${fcmToken}`).slice(0, 32);
}

/**
 * Registers (or refreshes) the FCM token of one of her devices. The same token twice is one document. An FCM token
 * belongs to one app install, so when it arrives for this account it leaves any other account it was kept for
 * (ENTRY-ACCOUNT-07): after a sign-out that could not unregister it (offline) and a sign-in to another account, the
 * previous account's pushes must not ring on this iPhone.
 */
export const registerDevice = defineUseCase({
  name: 'registerDevice',
  access: 'owner',
  ...contract.registerDevice,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const doc: DeviceDoc = {
      fcmToken: input.fcmToken,
      platform: input.platform,
      ...(input.locale ? { locale: input.locale } : {}),
      lastSeenAt: ts(deps.now())
    };
    await refs(deps.db).device(uid, deviceId(input.fcmToken)).set(doc);
    const elsewhere = await deps.db.collectionGroup(C.tokens).where('fcmToken', '==', input.fcmToken).get();
    const stale = elsewhere.docs.filter((found) => found.ref.parent.parent?.id !== uid);
    await Promise.all(stale.map((found) => found.ref.delete()));
    if (stale.length > 0) deps.log.info('device.movedAccount', { uid, count: stale.length });
    return { ok: true as const };
  }
});
