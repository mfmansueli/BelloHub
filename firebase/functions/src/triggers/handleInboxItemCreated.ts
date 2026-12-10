import type { Deps } from '../app/Deps.js';
import type { InboxItemDoc } from '../lib/docs.js';
import { notifyOwner } from '../push/notifyOwner.js';
import type { PushMessage } from '../push/PushSender.js';
import { MAILBOX_RING_MINUTES } from '../config/limits.js';

/**
 * A sealed item arrived (docs/06 section 3.5, D67): a generic alert that names the event only ("Something new from a
 * client") and wakes the app to open the item; her quiet hours hold it, and a check-in with her "Client check-ins"
 * switch off only wakes the app. A client's photo of herself (`avatar`, D177) always only wakes the app: no alert. The
 * item's kind decides that and never reaches the payload. An answer through a form link (FORMS-B, kind `form`, or
 * `intake` from a health-form link) rings like a health form: the same alert, never the client or the form. D188: a
 * photo or a file sent with a form answer (`formPhoto`, `formFile`) only wakes the app (the answer rings once); a
 * consent signed by link (`consentSignature`) rings with "A client signed a consent", never who or which. The address of
 * a home visit (`address`, D236) only wakes the app: its booking or its move rings on its own. SEC-09: at most one ring
 * per `MAILBOX_RING_MINUTES`; the items after it in that window only wake the app (the app collects them all and stays
 * quiet once the server has rung, D67), so a burst of items is one alert, not twenty.
 */
export async function handleInboxItemCreated(deps: Deps, ownerUid: string, itemId: string, kind?: InboxItemDoc['kind']): Promise<void> {
  const message: PushMessage = { kind: 'mailbox', id: itemId, ...(kind === 'consentSignature' ? { mailboxEvent: 'signed' as const } : {}) };
  // A data request starts a legal deadline (D71): it always rings, never folded into an earlier alert.
  const coalesce = kind === 'datarequest' ? undefined : { scope: 'mailbox' as const, minutes: MAILBOX_RING_MINUTES };
  await notifyOwner(deps, ownerUid, message, kind ? { mailboxKind: kind } : {}, coalesce);
}
