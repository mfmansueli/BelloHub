import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { ensureAccountExists } from '../lib/account.js';
import type { NotificationPrefsDoc } from '../lib/notificationPrefs.js';
import { consumeRate } from '../lib/rateLimit.js';
import { refs, ts } from '../lib/store.js';

/**
 * SET-02: her "New bookings" and "Cancellations" switches and her quiet hours, so the pushes the server sends follow
 * them (`notifyOwner`, `pushDelivery`). The whole choice is replaced each time; the same value again changes nothing
 * but the date. Owner-written on purpose: it only decides what reaches her own phone.
 */
export const setNotificationPrefs = defineUseCase({
  name: 'setNotificationPrefs',
  access: 'owner',
  ...contract.setNotificationPrefs,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    await ensureAccountExists(deps, uid, ctx);
    const now = ts(deps.now());
    const prefs: NotificationPrefsDoc = {
      newBookings: input.newBookings,
      cancellations: input.cancellations,
      ...(input.clientCheckIns === undefined ? {} : { clientCheckIns: input.clientCheckIns }),
      ...(input.quietHours ? { quietHours: input.quietHours } : {}),
      timeZoneID: input.timeZoneID,
      updatedAt: now
    };
    await refs(deps.db).account(uid).update({ notificationPrefs: prefs, updatedAt: now });
    deps.log.info('account.notificationPrefs', { uid, status: input.quietHours ? 'quietHours' : 'always' });
    return { ok: true as const };
  }
});
