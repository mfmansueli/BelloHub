import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import type { AccountDoc, FormLinkDoc, IntakeFormDoc, PublicProfileDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { requestSlots } from '../contracts/forms.js';
import { consentPagePath } from '../lib/consentPages.js';
import { formLinkTimes, formLinkToken, formLinkTokenHash, isSameFormLink } from '../lib/formLinks.js';
import { consumeRate } from '../lib/rateLimit.js';
import { proAllowed } from '../lib/proPlan.js';
import { dataOf, ms, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * FORMS-B (D132): the individual link to one form version for one client (`<web>/f/<token>`). The token is derived
 * from the app's `linkId` (`formLinkToken`) and only its hash is stored, so asking again for the same id returns the
 * same URL and expiry (idempotent; another form under the same id is CONFLICT). An existing link is answered before any
 * other check: a link she already shared keeps working when her plan ends (D121). A new one needs her published page
 * (`NOT_PUBLISHED`), and for the health form her published intake form (`NOT_FOUND`); one of her own forms needs an
 * active plan (`PRO_REQUIRED`, `serverKnowsPlan`), the health form never. D188: a consent by link (`consent`) is Pro like
 * her forms (Q5); a form's photo and file requests become the link's slots (SEC-09); `visit` keeps only the time of the
 * visit it was sent for. D229: a consent with a document needs every page stored first (`putConsentPages`), else
 * NOT_FOUND. The document never holds anything about the client. P9 (W9, D253): a health link may carry `prefill`, the
 * client's previous answers sealed by the app with a key the server never receives; it is stored opaque, and the same
 * link asked again keeps the prefill it was first made with (`isSameFormLink` ignores it). Logs ids only; the token and the URL
 * never leave the response.
 */
export const createFormLink = defineUseCase({
  name: 'createFormLink',
  access: 'owner',
  ...contract.createFormLink,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'formLinkOwner', uid, RATE.formLinkOwner);
    const now = deps.now();
    const r = refs(deps.db);
    const ref = r.formLink(input.linkId);
    const token = formLinkToken(deps.pepper, input.linkId);
    const kind: FormLinkDoc['kind'] = input.consent ? 'consent' : input.form ? 'custom' : 'health';
    // D229: a consent's document is served page by page, so every page must already be stored (putConsentPages).
    for (const page of input.consent?.document?.pages ?? []) {
      if (!(await deps.blobs.exists(consentPagePath(uid, page.sha256)))) throw new AppError('NOT_FOUND');
    }

    const outcome = await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const existing = dataOf<FormLinkDoc>(await reader.doc(ref));
      if (existing) {
        if (!isSameFormLink(existing, uid, input.form, input.consent)) throw new AppError('CONFLICT');
        return { expiresAt: ms(existing.expiresAt), reused: true };
      }
      const account = dataOf<AccountDoc>(await reader.doc(r.account(uid)));
      const profile = account?.slug ? dataOf<PublicProfileDoc>(await reader.doc(r.profile(account.slug))) : undefined;
      if (!account || !profile) throw new AppError('NOT_PUBLISHED');

      let formVersion: number;
      if (kind === 'health') {
        const intake = dataOf<IntakeFormDoc>(await reader.doc(r.intakeForm(uid)));
        if (!intake) throw new AppError('NOT_FOUND');
        formVersion = intake.formVersion;
      } else {
        if (!proAllowed(deps, account, now)) throw new AppError('PRO_REQUIRED');
        formVersion = input.consent?.version ?? input.form?.version ?? 1;
      }
      const times = formLinkTimes(now);
      const slots = input.form ? requestSlots(input.form) : { photos: 0, files: 0 };
      const link: FormLinkDoc = {
        ownerUid: uid,
        tokenHash: formLinkTokenHash(token),
        kind,
        ...(input.form === undefined ? {} : { form: input.form }),
        ...(input.consent === undefined ? {} : { consent: input.consent }),
        formVersion,
        ...(input.visit ? { visit: { startsAt: ts(Date.parse(input.visit.startsAt)), timeZone: input.visit.timeZone } } : {}),
        ...(kind === 'health' && input.prefill ? { prefill: input.prefill } : {}),
        ...(slots.photos > 0 ? { photoSlots: slots.photos } : {}),
        ...(slots.files > 0 ? { fileSlots: slots.files } : {}),
        createdAt: ts(now),
        expiresAt: ts(times.expiresAt),
        purgeAt: ts(times.purgeAt)
      };
      tx.create(ref, link);
      return { expiresAt: times.expiresAt, reused: false };
    });

    deps.log.info('formLink.created', { uid, linkId: input.linkId, kind, status: outcome.reused ? 'reused' : 'new' });
    return { url: `${deps.settings.webBaseUrl}/f/${token}`, expiresAt: iso(outcome.expiresAt) };
  }
});
