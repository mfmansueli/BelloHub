import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { KEY_REQUEST_MINUTES, MAX_OPEN_KEY_REQUESTS, RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/devices.js';
import { refuseRemovedDevice } from '../lib/devices.js';
import type { KeyRequestDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { isOpen, signedInWith } from '../lib/keyRequests.js';
import { consumeRatesTogether } from '../lib/rateLimit.js';
import { refs, ts } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';
import { notifyOwner } from '../push/notifyOwner.js';

/**
 * K4 (D343, D346): a device without her vault key asks her other devices for it. It posts a temporary X25519 public key;
 * both devices compute the 6 digits from the request id and that key, so a session thief posing as her new iPhone shows
 * another number (it cannot pick the id). A malicious server could still match the digits (docs/06 section 4.6). The request lives 10 minutes; a device has one at a time (a new one replaces it) and an account at most 3.
 * Her other devices get one generic push (`push.device.keyRequest`): the event only.
 */
export const createKeyRequest = defineUseCase({
  name: 'createKeyRequest',
  access: 'owner',
  ...contract.createKeyRequest,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRatesTogether(deps, [
      { scope: 'keyRequestOwner', subject: uid, rate: RATE.keyRequestOwner },
      { scope: 'keyRequestOwnerDay', subject: uid, rate: RATE.keyRequestOwnerDay },
      { scope: 'keyRequestIp', subject: ctx.ipHash, rate: RATE.keyRequestIp }
    ]);
    await refuseRemovedDevice(deps, uid, input.deviceId);
    const r = refs(deps.db);
    const now = deps.now();
    // The server picks the id after the caller committed to its public key: with an id of the caller's choosing, a session
    // holder could read her open request (getKeyRequests) and try ids offline until its own number matched hers.
    const requestId = deps.random.uuid();
    const expiresAt = now + KEY_REQUEST_MINUTES * 60_000;
    await runTransaction(deps.db, async (tx) => {
      // Equality on the owner only (no composite index to forget); an account holds a handful at most.
      const mine = await tx.get(r.keyRequests().where('ownerUid', '==', uid));
      const open = mine.docs.filter((doc) => isOpen(doc.data() as KeyRequestDoc, now));
      const replaced = open.filter((doc) => (doc.data() as KeyRequestDoc).deviceId === input.deviceId);
      if (open.length - replaced.length >= MAX_OPEN_KEY_REQUESTS) {
        throw new AppError('RATE_LIMITED', { retryAfterSeconds: KEY_REQUEST_MINUTES * 60 });
      }
      for (const doc of replaced) tx.delete(doc.ref);
      tx.create(r.keyRequest(requestId), {
        ownerUid: uid,
        deviceId: input.deviceId,
        model: input.model,
        signedInWith: signedInWith(ctx.signInProvider),
        publicKey: input.publicKey,
        status: 'pending',
        createdAt: ts(now),
        expiresAt: ts(expiresAt)
      } satisfies KeyRequestDoc);
    });
    await notifyOwner(deps, uid, { kind: 'keyRequest', id: requestId }, { exceptDeviceId: input.deviceId });
    deps.log.info('keyRequest.created', { uid, requestId });
    return { requestId, expiresAt: iso(expiresAt) };
  }
});
