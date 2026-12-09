import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import { openedLinks } from '../lib/formLinks.js';
import { consumeRate } from '../lib/rateLimit.js';
import { refs } from '../lib/store.js';

/**
 * P6 (D230): which of her form links the client opened, and when. The app asks about the links still waiting, so the
 * record can say "opened today 9:12" and the reminder can wait for it. Only her own links answer; another
 * professional's, a cancelled or purged one, and one nobody opened are simply missing, so ids are never probed. Reads
 * only: the opening is recorded by `getFormLinkContext`. Logs counts only.
 */
export const getFormLinkOpens = defineUseCase({
  name: 'getFormLinkOpens',
  access: 'owner',
  ...contract.getFormLinkOpens,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const r = refs(deps.db);
    const snapshots = await deps.db.getAll(...input.linkIds.map((linkId) => r.formLink(linkId)));
    const opened = openedLinks(snapshots, uid, deps.now());
    deps.log.info('formLink.opensRead', { uid, count: opened.length });
    return { links: opened.map((link) => ({ linkId: link.linkId, openedAt: iso(link.openedAt) })) };
  }
});
