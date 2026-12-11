import { defineUseCase } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/public.js';
import { consentPagePath } from '../lib/consentPages.js';
import { sha256HexBytes } from '../lib/crypto.js';
import { AppError } from '../lib/errors.js';
import { findFormLinkByToken, formLinkTokenHash } from '../lib/formLinks.js';
import { consumeRates } from '../lib/rateLimit.js';
import { plainReader } from '../lib/store.js';

/**
 * D227, D229: one page of the document of a consent link, as the app drew it. Only the pages the link published, by
 * their place in it: the page never names a hash, so a token opens nothing but its own consent. Unknown or purged
 * links, a link that is not a consent with a document, and a page it does not have are NOT_FOUND; a cancelled link is
 * LINK_CANCELLED and an expired one LINK_EXPIRED, like `getFormLinkContext`, with the same rate limits. A stored page whose bytes no longer
 * match its hash is never served (NOT_FOUND).
 */
export const getConsentPage = defineUseCase({
  name: 'getConsentPage',
  access: 'token',
  ...contract.getConsentPage,
  async handle(deps, input, ctx) {
    await consumeRates(deps, [
      { scope: 'tokenCalls', subject: formLinkTokenHash(input.token), rate: RATE.tokenCallsToken },
      { scope: 'tokenIp', subject: ctx.ipHash, rate: RATE.tokenCallsIp }
    ]);
    const link = await findFormLinkByToken(plainReader, deps.db, input.token, deps.now());
    const page = link.data.kind === 'consent' ? link.data.consent?.document?.pages[input.page] : undefined;
    if (!page) throw new AppError('NOT_FOUND');
    const bytes = await deps.blobs.get(consentPagePath(link.data.ownerUid, page.sha256));
    if (!bytes || sha256HexBytes(bytes) !== page.sha256) throw new AppError('NOT_FOUND');
    return { contentType: 'image/jpeg' as const, data: bytes.toString('base64') };
  }
});
