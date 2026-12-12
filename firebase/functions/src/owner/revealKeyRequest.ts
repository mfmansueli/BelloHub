import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/devices.js';
import { refuseRemovedDevice } from '../lib/devices.js';
import type { KeyRequestDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { keyRequestCommitment, keyRequestStatus } from '../lib/keyRequests.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, refs, ts } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * K4 (D348): the asking device reveals its temporary public key and random value, once, and only after her other device
 * joined: revealing earlier would let whoever holds the key material pick the other random value to match the digits.
 * The server checks them against the commitment (KEY_MISMATCH); the check that protects her is the joined device's own.
 * Before the join: CONFLICT (keep polling getKeyRequest). The same values again are a retry. A removed device: DEVICE_REMOVED.
 */
export const revealKeyRequest = defineUseCase({
  name: 'revealKeyRequest',
  access: 'owner',
  ...contract.revealKeyRequest,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    await refuseRemovedDevice(deps, uid, input.deviceId);
    const r = refs(deps.db);
    const now = deps.now();
    await runTransaction(deps.db, async (tx) => {
      const doc = dataOf<KeyRequestDoc>(await tx.get(r.keyRequest(input.requestId)));
      if (doc?.ownerUid !== uid || doc.deviceId !== input.deviceId) throw new AppError('NOT_FOUND');
      const status = keyRequestStatus(doc, now);
      if (status === 'expired') throw new AppError('TOKEN_EXPIRED');
      if (status !== 'pending') throw new AppError('ALREADY_ANSWERED');
      if (!doc.approverNonce) throw new AppError('CONFLICT');
      if (keyRequestCommitment(input.publicKey, input.nonce) !== doc.commitment) throw new AppError('KEY_MISMATCH');
      if (doc.publicKey) {
        if (doc.publicKey === input.publicKey && doc.nonce === input.nonce) return;
        throw new AppError('CONFLICT');
      }
      tx.update(r.keyRequest(input.requestId), { publicKey: input.publicKey, nonce: input.nonce, revealedAt: ts(now) });
    });
    deps.log.info('keyRequest.revealed', { uid, requestId: input.requestId });
    return { ok: true as const };
  }
});
