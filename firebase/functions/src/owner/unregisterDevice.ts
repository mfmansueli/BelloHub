import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { consumeRate } from '../lib/rateLimit.js';
import { refs } from '../lib/store.js';

/** Sign-out on a device: every document of hers that holds its token goes, so it stops receiving pushes. */
export const unregisterDevice = defineUseCase({
  name: 'unregisterDevice',
  access: 'owner',
  ...contract.unregisterDevice,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const held = await refs(deps.db).devices(uid).where('fcmToken', '==', input.fcmToken).get();
    await Promise.all(held.docs.map((found) => found.ref.delete()));
    return { ok: true as const };
  }
});
