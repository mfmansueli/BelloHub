import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import { ensureAccountExists } from '../lib/account.js';
import type { AccountDoc, PagePreviewDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { PREVIEW_TTL_MS, previewTokenHash } from '../lib/pagePreview.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, refs, ts } from '../lib/store.js';
import { availabilityDocOf } from './publishAvailability.js';
import { pageDocOf, validateProfile } from './publishProfile.js';

/**
 * D280 (BB11, BB12): "See the whole page". Stores her draft page and hours as `publishProfile` and
 * `publishAvailability` would, in her one function-only preview document, and returns a token that opens it at
 * `<web>/v/<token>` for 30 minutes. Nothing is published: her page, slug, keyring and health form stay as they are. A
 * new preview replaces the one before, whose token then stops working. She must have claimed her link (like
 * `publishProfile`). Logs her uid only; the token and the URL never leave the response.
 */
export const createPagePreview = defineUseCase({
  name: 'createPagePreview',
  access: 'owner',
  ...contract.createPagePreview,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'preview', uid, RATE.previewOwner);
    validateProfile(input.profile);
    await ensureAccountExists(deps, uid, ctx);
    const r = refs(deps.db);
    const now = deps.now();
    const slug = dataOf<AccountDoc>(await r.account(uid).get())?.slug;
    if (!slug) throw new AppError('NOT_FOUND');

    const token = deps.random.token();
    const expiresAt = now + PREVIEW_TTL_MS;
    const doc: PagePreviewDoc = {
      ownerUid: uid,
      tokenHash: previewTokenHash(token),
      profile: pageDocOf(input.profile, slug, now),
      ...(input.availability ? { availability: availabilityDocOf(uid, input.availability, now) } : {}),
      intakeAvailable: input.profile.intake !== undefined,
      createdAt: ts(now),
      expiresAt: ts(expiresAt)
    };
    await r.pagePreview(uid).set(doc);
    deps.log.info('preview.created', { uid });
    return { token, url: `${deps.settings.webBaseUrl}/v/${token}`, expiresAt: iso(expiresAt) };
  }
});
