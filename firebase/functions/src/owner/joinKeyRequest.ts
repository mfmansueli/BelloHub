import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/devices.js';
import { requireRegisteredDevice } from '../lib/devices.js';
import type { KeyRequestDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { keyRequestStatus } from '../lib/keyRequests.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, refs, ts } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * K7 (D348): one of her other registered devices opens a request and adds its own random value, before the asking device
 * has revealed its key. The first device to join is the one that compares and approves; another gets ALREADY_ANSWERED
 * (it can still refuse). The same device again with the same value is a retry. The joined device keeps its value and
 * the commitment it saw itself: it never takes them back from the server.
 */
export const joinKeyRequest = defineUseCase({
  name: 'joinKeyRequest',
  access: 'owner',
  ...contract.joinKeyRequest,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    await requireRegisteredDevice(deps, uid, input.deviceId);
    const r = refs(deps.db);
    const now = deps.now();
    await runTransaction(deps.db, async (tx) => {
      const doc = dataOf<KeyRequestDoc>(await tx.get(r.keyRequest(input.requestId)));
      if (doc?.ownerUid !== uid) throw new AppError('NOT_FOUND');
      if (doc.deviceId === input.deviceId) throw new AppError('FORBIDDEN');
      const status = keyRequestStatus(doc, now);
      if (status === 'expired') throw new AppError('TOKEN_EXPIRED');
      if (status !== 'pending') throw new AppError('ALREADY_ANSWERED');
      if (doc.approverDeviceId) {
        if (doc.approverDeviceId === input.deviceId && doc.approverNonce === input.nonce) return;
        throw new AppError('ALREADY_ANSWERED');
      }
      tx.update(r.keyRequest(input.requestId), { approverDeviceId: input.deviceId, approverNonce: input.nonce, joinedAt: ts(now) });
    });
    deps.log.info('keyRequest.joined', { uid, requestId: input.requestId });
    return { ok: true as const };
  }
});
