import type { Deps } from '../app/Deps.js';
import type { AccountDoc, DeviceDoc } from '../lib/docs.js';
import type { PushContext } from '../lib/notificationPrefs.js';
import { pushDelivery } from '../lib/notificationPrefs.js';
import { keyedHash } from '../lib/crypto.js';
import type { RateDoc } from '../lib/docs.js';
import { dataOf, ms, refs, ts } from '../lib/store.js';
import type { PushMessage } from './PushSender.js';

/** SEC-09, SEC-11: at most one alert of this scope per professional in `minutes`; the others are only wake-ups. */
export interface PushCoalescing {
  scope: 'mailbox' | 'waitlist';
  minutes: number;
}

/**
 * Whether an alert of this scope went to her less than `minutes` ago (a counter document in the rate collection, keyed
 * by a hash, so no new collection or rule is needed and the cleanup job removes it once it expires). A failure to tell is "no": the push rings as it did before.
 */
async function rangRecently(deps: Deps, ownerUid: string, coalesce: PushCoalescing): Promise<boolean> {
  try {
    const now = deps.now();
    const ref = refs(deps.db).rate(keyedHash(deps.pepper, 'rate', `pushRang|${coalesce.scope}|${ownerUid}`).slice(0, 40));
    return await deps.db.runTransaction(async (tx) => {
      const last = dataOf<RateDoc>(await tx.get(ref));
      if (last && ms(last.expiresAt) > now) return true;
      tx.set(ref, { count: 1, expiresAt: ts(now + coalesce.minutes * 60_000) } satisfies RateDoc);
      return false;
    });
  } catch {
    return false;
  }
}

/**
 * Pushes a kind and an id to every device of the professional (docs/11 section 7). Best effort: a failed push never
 * fails the action that caused it. Tokens FCM reports as gone are deleted. Her notification choices decide first
 * (SET-02, `pushDelivery`): a push she switched off is not sent (a mailbox item only wakes the app), one inside her
 * quiet hours is passive. `context.today` says the push is about a visit today, which always rings. Returns how many
 * devices were targeted.
 */
export async function notifyOwner(
  deps: Deps,
  ownerUid: string,
  message: PushMessage,
  context: PushContext = {},
  coalesce?: PushCoalescing
): Promise<number> {
  try {
    const r = refs(deps.db);
    const [account, snapshot] = await Promise.all([r.account(ownerUid).get(), r.devices(ownerUid).get()]);
    const delivery = pushDelivery(dataOf<AccountDoc>(account)?.notificationPrefs, message, deps.now(), context);
    if (delivery === 'skip') {
      deps.log.info('push.skipped', { ownerUid, kind: message.kind, reason: 'prefs' });
      return 0;
    }
    const targets = snapshot.docs
      .filter((doc) => doc.id !== context.exceptDeviceId)
      .map((doc) => ({ id: doc.id, fcmToken: (doc.data() as DeviceDoc).fcmToken }));
    if (targets.length === 0) return 0;
    // SEC-09, SEC-11: one ring per window; the ones after it only wake the app (it still collects every item).
    const rang = delivery === 'silent' || !coalesce ? false : await rangRecently(deps, ownerUid, coalesce);
    const sent: PushMessage =
      rang ? { ...message, silent: true } : delivery === 'passive' ? { ...message, passive: true } : delivery === 'silent' ? { ...message, silent: true } : message;
    const result = await deps.push.send(targets, sent);
    await Promise.all(result.invalidTargetIds.map((id) => r.device(ownerUid, id).delete()));
    deps.log.info('push.sent', {
      ownerUid, kind: message.kind, count: targets.length, failed: result.invalidTargetIds.length, ...(rang ? { reason: 'coalesced' } : {})
    });
    return targets.length;
  } catch {
    deps.log.warn('push.failed', { ownerUid, kind: message.kind });
    return 0;
  }
}
