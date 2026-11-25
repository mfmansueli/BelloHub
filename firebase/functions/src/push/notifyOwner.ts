import type { Deps } from '../app/Deps.js';
import type { AccountDoc, DeviceDoc } from '../lib/docs.js';
import type { PushContext } from '../lib/notificationPrefs.js';
import { pushDelivery } from '../lib/notificationPrefs.js';
import { dataOf, refs } from '../lib/store.js';
import type { PushMessage } from './PushSender.js';

/**
 * Pushes a kind and an id to every device of the professional (docs/11 section 7). Best effort: a failed push never
 * fails the action that caused it. Tokens FCM reports as gone are deleted. Her notification choices decide first
 * (SET-02, `pushDelivery`): a push she switched off is not sent (a mailbox item only wakes the app), one inside her
 * quiet hours is passive. `context.today` says the push is about a visit today, which always rings. Returns how many
 * devices were targeted.
 */
export async function notifyOwner(deps: Deps, ownerUid: string, message: PushMessage, context: PushContext = {}): Promise<number> {
  try {
    const r = refs(deps.db);
    const [account, snapshot] = await Promise.all([r.account(ownerUid).get(), r.devices(ownerUid).get()]);
    const delivery = pushDelivery(dataOf<AccountDoc>(account)?.notificationPrefs, message, deps.now(), context);
    if (delivery === 'skip') {
      deps.log.info('push.skipped', { ownerUid, kind: message.kind, reason: 'prefs' });
      return 0;
    }
    const targets = snapshot.docs.map((doc) => ({ id: doc.id, fcmToken: (doc.data() as DeviceDoc).fcmToken }));
    if (targets.length === 0) return 0;
    const sent: PushMessage =
      delivery === 'passive' ? { ...message, passive: true } : delivery === 'silent' ? { ...message, silent: true } : message;
    const result = await deps.push.send(targets, sent);
    await Promise.all(result.invalidTargetIds.map((id) => r.device(ownerUid, id).delete()));
    deps.log.info('push.sent', { ownerUid, kind: message.kind, count: targets.length, failed: result.invalidTargetIds.length });
    return targets.length;
  } catch {
    deps.log.warn('push.failed', { ownerUid, kind: message.kind });
    return 0;
  }
}
