import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { consentPagePath, pageProblem } from '../lib/consentPages.js';
import type { AccountDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { consumeRate } from '../lib/rateLimit.js';
import { proAllowed } from '../lib/proPlan.js';
import { dataOf, refs } from '../lib/store.js';

/**
 * D227, D229: the pages of her consent documents. Each is a JPEG named by its SHA-256 and stored once under her uid
 * (`consentPages/{uid}/{sha256}.jpg`), whatever the number of consents, versions and links that show it. A page with
 * data is checked (size, a JPEG, the bytes its hash names) and kept; the same page again changes nothing. A page with
 * no data is a question: `missing` lists those not stored yet, so the app sends only those. Pro like her consents
 * (Q5, `proAllowed`). A page is her own template, never anything about a client; it is not sealed, like her consent
 * text. Logs counts only.
 */
export const putConsentPages = defineUseCase({
  name: 'putConsentPages',
  access: 'owner',
  ...contract.putConsentPages,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'consentPagesOwner', uid, RATE.consentPagesOwner);
    const account = dataOf<AccountDoc>(await refs(deps.db).account(uid).get());
    if (!account) throw new AppError('NOT_PUBLISHED');
    if (!proAllowed(deps, account, deps.now())) throw new AppError('PRO_REQUIRED');

    const missing: string[] = [];
    let stored = 0;
    for (const page of input.pages) {
      const path = consentPagePath(uid, page.sha256);
      if (page.data === undefined) {
        if (!(await deps.blobs.exists(path))) missing.push(page.sha256);
        continue;
      }
      const bytes = Buffer.from(page.data, 'base64');
      if (pageProblem(bytes, page.sha256) !== null) throw new AppError('INVALID_ARGUMENT');
      if (!(await deps.blobs.exists(path))) {
        await deps.blobs.put(path, bytes, 'image/jpeg');
        stored += 1;
      }
    }
    deps.log.info('consentPages.put', { uid, count: input.pages.length, sent: stored, failed: missing.length });
    return { missing };
  }
});
