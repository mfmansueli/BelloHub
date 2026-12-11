import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/devices.js';
import { recordAudit } from '../lib/audit.js';
import { removeDeviceOf } from '../lib/devices.js';
import { consumeRate } from '../lib/rateLimit.js';

/**
 * "Remove device" in her device list (K16-K19, D342, D345): the device stops getting pushes at once, and its next call
 * to `registerDevice` answers DEVICE_REMOVED, so the app signs out and drops its local copy of the records (never item
 * deletions, which iCloud would mirror to her other devices). Its key requests close with it. The vault key is
 * not changed. Firebase Auth has no session per device, so the sign-out itself is done by that app; a lost or stolen
 * iPhone is locked or erased through Find My. Removing an id that is not there is still `ok` (a retry).
 */
export const removeDevice = defineUseCase({
  name: 'removeDevice',
  access: 'owner',
  ...contract.removeDevice,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    await removeDeviceOf(deps, uid, input.deviceId);
    await recordAudit(deps, { kind: 'deviceRemoved', uid });
    return { ok: true as const };
  }
});
