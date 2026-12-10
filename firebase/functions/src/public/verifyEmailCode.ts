import { defineUseCase } from '../app/UseCase.js';
import { EMAIL_CODE_MAX_ATTEMPTS, EMAIL_PROOF_TTL_SECONDS, RATE } from '../config/limits.js';
import * as contract from '../contracts/public.js';
import { safeEqualHex } from '../lib/crypto.js';
import type { EmailCodeDoc, EmailProofDoc } from '../lib/docs.js';
import { emailCodeKey, emailHashOf, proofHash } from '../lib/emailProof.js';
import { AppError } from '../lib/errors.js';
import { consumeRate, rateSpent } from '../lib/rateLimit.js';
import { dataOf, ms, refs, ts } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';
import { emailCodeHash } from './sendEmailCode.js';

/**
 * Turns a correct code into a short-lived, single-use proof that the caller controls the email (D31). SEC-10: the code
 * is the one sent for this page and purpose; wrong guesses count across new codes, and after
 * `RATE.emailCodeFailDay` of them in a day the address is locked for that page and purpose until the day is over.
 * SEC-27: the proof is for that page and that purpose only.
 */
export const verifyEmailCode = defineUseCase({
  name: 'verifyEmailCode',
  access: 'public',
  ...contract.verifyEmailCode,
  async handle(deps, input, ctx) {
    const emailHash = emailHashOf(deps.pepper, input.email);
    await consumeRate(deps, 'emailCodeVerify', `${ctx.ipHash}|${emailHash}`, RATE.emailCodeVerifyEmail);
    const codeKey = emailCodeKey(emailHash, input.slug, input.purpose);
    // The same answer as a wrong code: a locked address tells the caller nothing more.
    if (await rateSpent(deps, 'emailCodeFail', codeKey, RATE.emailCodeFailDay)) throw new AppError('INVALID_CODE');

    const now = deps.now();
    const r = refs(deps.db);
    const codeRef = r.emailCode(codeKey);
    const proof = deps.random.token();

    // A wrong guess must be COUNTED, so the transaction commits and the error is thrown afterwards.
    const outcome = await runTransaction(deps.db, async (tx) => {
      const doc = dataOf<EmailCodeDoc>(await tx.get(codeRef));
      if (!doc || ms(doc.expiresAt) <= now || doc.attempts >= EMAIL_CODE_MAX_ATTEMPTS) return 'invalid' as const;
      if (!safeEqualHex(doc.codeHash, emailCodeHash(deps.pepper, emailHash, input.code))) {
        if (doc.attempts + 1 >= EMAIL_CODE_MAX_ATTEMPTS) tx.delete(codeRef);
        else tx.update(codeRef, { attempts: doc.attempts + 1 });
        return 'wrong' as const;
      }
      tx.delete(codeRef);
      tx.set(r.emailProof(proofHash(proof)), {
        emailHash,
        slug: input.slug,
        purpose: input.purpose,
        expiresAt: ts(now + EMAIL_PROOF_TTL_SECONDS * 1000)
      } satisfies EmailProofDoc);
      return 'ok' as const;
    });
    if (outcome === 'wrong') {
      // The day's count of wrong guesses; the one past the limit locks the address (checked above on the next try).
      await consumeRate(deps, 'emailCodeFail', codeKey, RATE.emailCodeFailDay).catch(() => undefined);
    }
    if (outcome !== 'ok') throw new AppError('INVALID_CODE');
    return { proof, expiresInSeconds: 1800 as const };
  }
});
