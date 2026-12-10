import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { KEY_REQUEST_MINUTES, RATE } from '../config/limits.js';
import * as contract from '../contracts/devices.js';
import { writeAudit } from '../lib/audit.js';
import { removeDeviceOf, requireRegisteredDevice } from '../lib/devices.js';
import type { KeyRequestDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { keyRequestStatus } from '../lib/keyRequests.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, ms, refs, ts } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * K8-K10 (D343, D346, D348): one of her other registered devices answers a request, once. Approve comes only from the
 * device that joined, after the asking device revealed its key (D348; CONFLICT before, FORBIDDEN from another device),
 * and carries her vault seed sealed to that revealed public key (HPKE): the server keeps an envelope it cannot open until that device collects it
 * (the request then stays 10 more minutes). Refuse ("It's not me") removes the asking device at once (D345): no more
 * pushes, and its next registration answers DEVICE_REMOVED, so its app signs out.
 */
export const answerKeyRequest = defineUseCase({
  name: 'answerKeyRequest',
  access: 'owner',
  ...contract.answerKeyRequest,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    await requireRegisteredDevice(deps, uid, input.deviceId);
    const r = refs(deps.db);
    const now = deps.now();
    const asking = await runTransaction(deps.db, async (tx) => {
      const doc = dataOf<KeyRequestDoc>(await tx.get(r.keyRequest(input.requestId)));
      if (doc?.ownerUid !== uid) throw new AppError('NOT_FOUND');
      if (doc.deviceId === input.deviceId) throw new AppError('FORBIDDEN');
      const status = keyRequestStatus(doc, now);
      if (status === 'expired') throw new AppError('TOKEN_EXPIRED');
      if (status !== 'pending') throw new AppError('ALREADY_ANSWERED');
      const answered = { answeredBy: input.deviceId, answeredAt: ts(now) };
      if (input.answer === 'approve') {
        if (!doc.approverDeviceId || !doc.publicKey) throw new AppError('CONFLICT');
        if (doc.approverDeviceId !== input.deviceId) throw new AppError('FORBIDDEN');
      }
      if (input.answer === 'approve' && input.envelope) {
        tx.update(r.keyRequest(input.requestId), {
          ...answered,
          status: 'approved',
          envelope: input.envelope,
          expiresAt: ts(Math.max(ms(doc.expiresAt), now + KEY_REQUEST_MINUTES * 60_000))
        });
        writeAudit(tx, deps, { kind: 'keyRequestApproved', uid });
      } else {
        tx.update(r.keyRequest(input.requestId), { ...answered, status: 'refused' });
        writeAudit(tx, deps, { kind: 'keyRequestRefused', uid });
      }
      return doc.deviceId;
    });
    if (input.answer === 'refuse') await removeDeviceOf(deps, uid, asking);
    deps.log.info('keyRequest.answered', { uid, requestId: input.requestId, decision: input.answer });
    return { status: input.answer === 'approve' ? ('approved' as const) : ('refused' as const) };
  }
});
