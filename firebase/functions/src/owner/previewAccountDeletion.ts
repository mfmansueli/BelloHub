import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { connectedDeviceCount } from '../lib/connectedDevices.js';
import { upcomingConfirmedBookings } from '../lib/deletion.js';
import type { DeviceDoc } from '../lib/docs.js';
import { consumeRate } from '../lib/rateLimit.js';
import { refs } from '../lib/store.js';

/**
 * ENTRY-04: what deleting the account would do to her clients, for the delete offer step: how many confirmed visits
 * still to come would be cancelled (each client is e-mailed by `deleteAccount`). L3: how many of her devices are signed
 * in (one per push token), for "That includes the 2 devices signed in to this account". Reads only; counts, no names,
 * no tokens.
 */
export const previewAccountDeletion = defineUseCase({
  name: 'previewAccountDeletion',
  access: 'owner',
  ...contract.previewAccountDeletion,
  async handle(deps, _input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const [upcoming, tokens] = await Promise.all([
      upcomingConfirmedBookings(deps, uid),
      refs(deps.db).devices(uid).select('fcmToken').get()
    ]);
    const devices = connectedDeviceCount(tokens.docs.map((doc) => doc.data() as Pick<DeviceDoc, 'fcmToken'>));
    return { upcomingBookings: upcoming.length, devices };
  }
});
