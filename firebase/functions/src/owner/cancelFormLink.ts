import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import type { FormLinkDoc } from '../lib/docs.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * FORMS-B: she cancels a form link she made. W8c (defect #33): the document is replaced by what the page needs to say
 * she cancelled it and name her (owner, token hash, times; the form, consent, visit, items and opening go), so the page
 * answers LINK_CANCELLED with her public address. Removed at `purgeAt` like any link. Idempotent: an absent or already
 * cancelled link, or one that is not hers (ids are never probed), is also `ok` and nothing changes. An answer that
 * already arrived stays in her mailbox.
 */
export const cancelFormLink = defineUseCase({
  name: 'cancelFormLink',
  access: 'owner',
  ...contract.cancelFormLink,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const ref = refs(deps.db).formLink(input.linkId);
    const removed = await runTransaction(deps.db, async (tx) => {
      const link = dataOf<FormLinkDoc>(await txReader(tx).doc(ref));
      if (link?.ownerUid !== uid || link.cancelledAt !== undefined) return false;
      const left: Pick<FormLinkDoc, 'ownerUid' | 'tokenHash' | 'kind' | 'createdAt' | 'expiresAt' | 'purgeAt' | 'cancelledAt'> = {
        ownerUid: link.ownerUid,
        tokenHash: link.tokenHash,
        kind: link.kind,
        createdAt: link.createdAt,
        expiresAt: link.expiresAt,
        purgeAt: link.purgeAt,
        cancelledAt: ts(deps.now())
      };
      tx.set(ref, left);
      return true;
    });
    if (removed) deps.log.info('formLink.cancelled', { uid, linkId: input.linkId });
    return { ok: true as const };
  }
});
