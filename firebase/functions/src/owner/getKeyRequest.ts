import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/devices.js';
import { isRemovedDevice } from '../lib/devices.js';
import type { KeyRequestDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { keyRequestStatus } from '../lib/keyRequests.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, ms, refs } from '../lib/store.js';

/**
 * K4, K5, K20, K21 (D343, D346, D348): the asking device follows its own request: pending (with `approverNonce` once her
 * other device joined: the moment to call revealKeyRequest and show the number), approved (with the envelope sealed to
 * its public key), refused ("It's not me": the device was removed, so the app signs out), or expired. Only the device
 * that asked sees it; anyone else gets NOT_FOUND. A device she removed reads `refused` and never the envelope, whatever the request says.
 */
export const getKeyRequest = defineUseCase({
  name: 'getKeyRequest',
  access: 'owner',
  ...contract.getKeyRequest,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const [snap, removed] = await Promise.all([refs(deps.db).keyRequest(input.requestId).get(), isRemovedDevice(deps, uid, input.deviceId)]);
    const doc = dataOf<KeyRequestDoc>(snap);
    if (doc?.ownerUid !== uid || doc.deviceId !== input.deviceId) throw new AppError('NOT_FOUND');
    if (removed) return { status: 'refused' as const, expiresAt: iso(ms(doc.expiresAt)) };
    const status = keyRequestStatus(doc, deps.now());
    return {
      status,
      expiresAt: iso(ms(doc.expiresAt)),
      ...(status === 'pending' && doc.approverNonce ? { approverNonce: doc.approverNonce } : {}),
      ...(status === 'approved' && doc.envelope ? { envelope: { v: 1 as const, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305' as const, enc: doc.envelope.enc, ct: doc.envelope.ct } } : {})
    };
  }
});
