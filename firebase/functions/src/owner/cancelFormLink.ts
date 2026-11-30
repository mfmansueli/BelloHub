import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import type { FormLinkDoc } from '../lib/docs.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, refs, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * FORMS-B: she cancels a form link she made. The document goes, so the page answers NOT_FOUND ("this link no longer
 * works"). Idempotent: an absent link, or one that is not hers (ids are never probed), is also `ok` and nothing changes.
 * An answer that already arrived stays in her mailbox.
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
      if (link?.ownerUid !== uid) return false;
      tx.delete(ref);
      return true;
    });
    if (removed) deps.log.info('formLink.cancelled', { uid, linkId: input.linkId });
    return { ok: true as const };
  }
});
