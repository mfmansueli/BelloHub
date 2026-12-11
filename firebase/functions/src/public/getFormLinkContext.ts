import { defineUseCase } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/public.js';
import type { PublicConsentWire, PublicFormWire } from '../contracts/forms.js';
import type { AccountDoc, IntakeFormDoc, PublicProfileDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { findFormLinkByToken, formLinkTokenHash, isFirstOpening, recordOpening } from '../lib/formLinks.js';
import { consumeRates } from '../lib/rateLimit.js';
import { dataOf, ms, plainReader, refs } from '../lib/store.js';

/**
 * FORMS-B (D132): what the page of an individual form link needs to show and seal it. Her own form is served as it was
 * published into the link (that version, word for word); the health form is her CURRENT one, like the booking's form
 * page. A consent (D188) is served as it was published into the link, word for word, with its hash. `visit` names
 * the appointment it was sent for (a time only). `answered` lets the page say the form was already sent. Unknown links are NOT_FOUND, cancelled ones
 * LINK_CANCELLED (W8c) and expired ones LINK_EXPIRED, both with her public `slug` (W8a); her page or health form taken down is NOT_FOUND. Rate limited like `getFormContext`.
 * P6 (D230): the first opening of a link nobody answered yet is recorded as `openedAt`, a time only, for her app's
 * "opened" and reminder (`getFormLinkOpens`); a failed write never stops the page.
 * P9 (W8b, D254): `answeredAt` says when the one answer arrived, a time only.
 * W9 (D253 option 3): a health link made for a returning client says `update`, so the page asks what changed; it
 * never carries her earlier answers.
 */
export const getFormLinkContext = defineUseCase({
  name: 'getFormLinkContext',
  access: 'token',
  ...contract.getFormLinkContext,
  async handle(deps, input, ctx) {
    await consumeRates(deps, [
      { scope: 'tokenCalls', subject: formLinkTokenHash(input.token), rate: RATE.tokenCallsToken },
      { scope: 'tokenIp', subject: ctx.ipHash, rate: RATE.tokenCallsIp }
    ]);
    const r = refs(deps.db);
    const link = await findFormLinkByToken(plainReader, deps.db, input.token, deps.now());
    const { ownerUid } = link.data;
    const account = dataOf<AccountDoc>(await r.account(ownerUid).get());
    const profile = account?.slug ? dataOf<PublicProfileDoc>(await r.profile(account.slug).get()) : undefined;
    if (!profile) throw new AppError('NOT_FOUND');
    if (isFirstOpening(link.data)) {
      try {
        await recordOpening(deps.db, link.ref, deps.now());
      } catch {
        deps.log.warn('formLink.openNotRecorded', { linkId: link.id });
      }
    }

    let content:
      | { kind: 'custom'; form: PublicFormWire }
      | { kind: 'health'; formVersion: number; template: Record<string, unknown>; update?: true }
      | { kind: 'consent'; consent: PublicConsentWire };
    if (link.data.kind === 'custom') {
      if (!link.data.form) throw new AppError('NOT_FOUND');
      content = { kind: 'custom', form: link.data.form };
    } else if (link.data.kind === 'consent') {
      if (!link.data.consent) throw new AppError('NOT_FOUND');
      content = { kind: 'consent', consent: link.data.consent };
    } else {
      const intake = dataOf<IntakeFormDoc>(await r.intakeForm(ownerUid).get());
      if (!intake) throw new AppError('NOT_FOUND');
      content = {
        kind: 'health',
        formVersion: intake.formVersion,
        template: intake.template,
        ...(link.data.update ? { update: true as const } : {})
      };
    }
    return {
      linkId: link.id,
      slug: profile.slug,
      professional: {
        displayName: profile.displayName,
        ...(profile.businessName ? { businessName: profile.businessName } : {}),
        ...(profile.whatsappE164 ? { whatsappE164: profile.whatsappE164 } : {}),
        locales: profile.locales
      },
      inboxKey: profile.inboxKey,
      expiresAt: iso(ms(link.data.expiresAt)),
      answered: link.data.answeredAt !== undefined,
      ...(link.data.answeredAt ? { answeredAt: iso(ms(link.data.answeredAt)) } : {}),
      ...(link.data.visit ? { visit: { startsAt: iso(ms(link.data.visit.startsAt)), timeZone: link.data.visit.timeZone } } : {}),
      content
    };
  }
});
