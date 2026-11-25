import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { MOVED_SLUG_DAYS, RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { ensureAccountExists } from '../lib/account.js';
import { writeAudit } from '../lib/audit.js';
import type { AccountDoc, SlugDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * Claims the booking address in a transaction (`slugs/{slug}` is the unique claim). Claiming a new one removes the old
 * public page (the app publishes the profile again under the new slug) and keeps the old claim as a redirect for
 * `MOVED_SLUG_DAYS` (D62-10): links she already shared keep working, and nobody else can take the address meanwhile.
 * Older addresses that pointed to the one she leaves now point to the new one, so a redirect is never two hops; taking
 * an old address back makes it her page again.
 */
export const claimSlug = defineUseCase({
  name: 'claimSlug',
  access: 'owner',
  ...contract.claimSlug,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'slugCheck', uid, RATE.slugCheckOwner);
    await ensureAccountExists(deps, uid, ctx);
    const r = refs(deps.db);
    const now = deps.now();

    await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const account = dataOf<AccountDoc>(await reader.doc(r.account(uid)));
      const claim = dataOf<SlugDoc>(await reader.doc(r.slug(input.slug)));
      if (claim && claim.ownerUid !== uid) throw new AppError('SLUG_TAKEN');
      if (claim && account?.slug === input.slug) return;
      const leaving = account?.slug && account.slug !== input.slug ? account.slug : undefined;
      const moved = leaving
        ? (await reader.query(r.slugs().where('ownerUid', '==', uid))).docs.filter(
            (doc) => doc.id !== input.slug && doc.id !== leaving && (doc.data() as SlugDoc).movedTo !== undefined
          )
        : [];

      // A new address, or one of her old ones taken back (it stops redirecting).
      tx.set(r.slug(input.slug), { ownerUid: uid, claimedAt: ts(now) } satisfies SlugDoc);
      if (leaving) {
        const redirect = { movedTo: input.slug, movedAt: ts(now), expiresAt: ts(now + MOVED_SLUG_DAYS * 86_400_000) };
        tx.set(r.slug(leaving), { ownerUid: uid, claimedAt: ts(now), ...redirect } satisfies SlugDoc);
        for (const doc of moved) tx.update(doc.ref, { movedTo: input.slug });
        tx.delete(r.profile(leaving));
        writeAudit(tx, deps, { kind: 'slugChanged', uid });
      }
      tx.update(r.account(uid), { slug: input.slug, updatedAt: ts(now) });
    });
    return { slug: input.slug };
  }
});
