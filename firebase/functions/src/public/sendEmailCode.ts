import { defineUseCase } from '../app/UseCase.js';
import { EMAIL_CODE_HOLD_SECONDS, EMAIL_CODE_TTL_SECONDS, EMAIL_RESEND_SECONDS } from '../config/limits.js';
import * as contract from '../contracts/public.js';
import { keyedHash } from '../lib/crypto.js';
import type { EmailCodeDoc, HoldDoc, PublicProfileDoc, SlugDoc } from '../lib/docs.js';
import { emailCodeKey, emailHashOf } from '../lib/emailProof.js';
import { AppError } from '../lib/errors.js';
import { findHoldsByKey } from '../lib/holds.js';
import { spendCodeEmail } from '../lib/emailBudget.js';
import { plainText } from '../lib/emailText.js';
import { dataOf, ms, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

export function emailCodeHash(pepper: string, emailHash: string, code: string): string {
  return keyedHash(pepper, 'emailcode', `${emailHash}:${code}`);
}

/**
 * Emails a 6-digit code (D31, D37): the always-available fallback when SMS fails or the country is not on the SMS
 * allow-list. The code is stored hashed, expires in 10 minutes, and a resend waits 30 seconds. The answer is the same
 * whether or not the address is known to anyone.
 *
 * A booking code also stretches the browser's soft hold (`holdKey`) so it lasts as long as the code: a client who waits
 * for the e-mail must not lose her time to the 5 minute hold (D32). Only a live soft hold is extended, never revived.
 */
export const sendEmailCode = defineUseCase({
  name: 'sendEmailCode',
  access: 'public',
  ...contract.sendEmailCode,
  async handle(deps, input, ctx) {
    const r = refs(deps.db);
    // Her page is read beside the claim (for the name in the e-mail): one round trip, not two.
    const [claimSnapshot, profileSnapshot] = await Promise.all([r.slug(input.slug).get(), r.profile(input.slug).get()]);
    const claim = dataOf<SlugDoc>(claimSnapshot);
    if (!claim) throw new AppError('NOT_FOUND');
    if (!deps.messenger.emailAvailable) throw new AppError('NOT_CONFIGURED');

    const emailHash = emailHashOf(deps.pepper, input.email);
    // SEC-01: the caller's limits, then the address's, the professional's and the project's day (lib/emailBudget.ts).
    await spendCodeEmail(deps, { ownerUid: claim.ownerUid, emailHash, ipHash: ctx.ipHash });

    const now = deps.now();
    const code = deps.settings.fixedEmailCode ?? deps.random.code6();
    // SEC-10: one code per address, page and purpose: a send for another page cannot replace this one.
    const ref = r.emailCode(emailCodeKey(emailHash, input.slug, input.purpose));
    await runTransaction(deps.db, async (tx) => {
      const previous = dataOf<EmailCodeDoc>(await tx.get(ref));
      if (previous && now - ms(previous.sentAt) < EMAIL_RESEND_SECONDS * 1000) {
        const wait = Math.ceil((EMAIL_RESEND_SECONDS * 1000 - (now - ms(previous.sentAt))) / 1000);
        throw new AppError('RATE_LIMITED', { retryAfterSeconds: wait });
      }
      // SEC-10: a new code keeps the wrong guesses of the live one, so sending again never buys more tries.
      const carried = previous && ms(previous.expiresAt) > now ? previous.attempts : 0;
      tx.set(ref, {
        codeHash: emailCodeHash(deps.pepper, emailHash, code),
        purpose: input.purpose,
        attempts: carried,
        sentAt: ts(now),
        expiresAt: ts(now + EMAIL_CODE_TTL_SECONDS * 1000)
      } satisfies EmailCodeDoc);
    });

    const profile = dataOf<PublicProfileDoc>(profileSnapshot);
    // The hold is stretched while the e-mail goes out (the client waits for this answer). The e-mail is still awaited:
    // after the answer a 2nd-gen function may lose its CPU, and a code that never leaves must not look sent.
    const [stretched, sent] = await Promise.allSettled([
      input.purpose === 'booking' && input.holdKey
        ? extendSoftHold(deps.db, claim.ownerUid, input.holdKey, now + EMAIL_CODE_HOLD_SECONDS * 1000, now)
        : Promise.resolve(),
      deps.messenger.sendEmail({
        template: 'verificationCode',
        to: input.email,
        locale: input.locale,
        vars: { code, professional: plainText(profile?.displayName ?? '') }
      })
    ]);
    if (sent.status === 'rejected') {
      await ref.delete();
      throw sent.reason;
    }
    // A hold that could not be stretched keeps its own five minutes; the code is out, so the answer stays a success.
    if (stretched.status === 'rejected') deps.log.warn('emailCode.holdNotExtended', { kind: input.purpose });
    deps.log.info('emailCode.sent', { kind: input.purpose });
    deps.log.info('email.sent', { template: 'verificationCode' });
    return { resendAfterSeconds: 30 as const, expiresInSeconds: 1800 as const };
  }
});

/** Moves the expiry of her live soft hold to `until` (never shortens it, never touches an offer hold). */
async function extendSoftHold(
  db: Parameters<typeof runTransaction>[0],
  ownerUid: string,
  holdKey: string,
  until: number,
  now: number
): Promise<void> {
  await runTransaction(db, async (tx) => {
    const holds = await findHoldsByKey(txReader(tx), db, ownerUid, holdKey);
    for (const hold of holds) {
      const data: HoldDoc = hold.data;
      if (data.kind !== 'soft' || ms(data.expiresAt) <= now || ms(data.expiresAt) >= until) continue;
      tx.update(hold.snapshot.ref, { expiresAt: ts(until) });
    }
  });
}
