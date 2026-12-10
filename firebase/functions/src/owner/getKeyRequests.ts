import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/devices.js';
import { requireRegisteredDevice } from '../lib/devices.js';
import type { KeyRequestDoc } from '../lib/docs.js';
import { isOpen, pendingView } from '../lib/keyRequests.js';
import { consumeRate } from '../lib/rateLimit.js';
import { ms, refs } from '../lib/store.js';

/**
 * K7 (D343): the open key requests of her account, for one of her registered devices to approve or refuse (opened from
 * the push or on foreground). Never the asking device's own request.
 */
export const getKeyRequests = defineUseCase({
  name: 'getKeyRequests',
  access: 'owner',
  ...contract.getKeyRequests,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    await requireRegisteredDevice(deps, uid, input.deviceId);
    const now = deps.now();
    const mine = await refs(deps.db).keyRequests().where('ownerUid', '==', uid).get();
    const requests = mine.docs
      .map((doc) => ({ id: doc.id, data: doc.data() as KeyRequestDoc }))
      .filter(({ data }) => isOpen(data, now) && data.deviceId !== input.deviceId)
      .sort((a, b) => ms(a.data.createdAt) - ms(b.data.createdAt))
      .map(({ id, data }) => pendingView(id, data));
    return { requests };
  }
});
