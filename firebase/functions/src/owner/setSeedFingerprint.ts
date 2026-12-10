import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/devices.js';
import { ensureAccountExists } from '../lib/account.js';
import { writeAudit } from '../lib/audit.js';
import type { AccountDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { consumeRate } from '../lib/rateLimit.js';
import { requireRecentSignIn } from '../lib/recentSignIn.js';
import { dataOf, refs, ts } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * One vault key per account (D346, multi-device plan option A). The first device that holds a key sets the account's seed
 * fingerprint (a hash the app computes, never the key); a device whose key has another fingerprint gets SEED_MISMATCH
 * and waits for the right key (iCloud Keychain, an approval, the recovery key) instead of making records nobody else can
 * open. `replace` is K23, "Start with a new key": irreversible for what the old key sealed, so it needs a sign-in of the
 * last 5 minutes (D347). The account document is readable by her, so the app also reads the value there.
 */
export const setSeedFingerprint = defineUseCase({
  name: 'setSeedFingerprint',
  access: 'owner',
  ...contract.setSeedFingerprint,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'publish', uid, RATE.publishOwner);
    const now = deps.now();
    if (input.replace === true) requireRecentSignIn(ctx, now);
    await ensureAccountExists(deps, uid, ctx);
    const r = refs(deps.db);
    const fingerprint = await runTransaction(deps.db, async (tx) => {
      const account = dataOf<AccountDoc>(await tx.get(r.account(uid)));
      if (!account) throw new AppError('NOT_FOUND');
      if (account.seedFingerprint === input.fingerprint) return input.fingerprint;
      if (account.seedFingerprint && input.replace !== true) throw new AppError('SEED_MISMATCH');
      tx.update(r.account(uid), { seedFingerprint: input.fingerprint, seedFingerprintAt: ts(now) });
      if (account.seedFingerprint) writeAudit(tx, deps, { kind: 'seedFingerprintChanged', uid });
      return input.fingerprint;
    });
    return { fingerprint };
  }
});
