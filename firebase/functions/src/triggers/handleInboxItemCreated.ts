import type { Deps } from '../app/Deps.js';
import type { InboxItemDoc } from '../lib/docs.js';
import { notifyOwner } from '../push/notifyOwner.js';

/**
 * A sealed item arrived (docs/06 section 3.5, D67): a generic alert that names the event only ("Something new from a
 * client") and wakes the app to open the item; her quiet hours hold it, and a check-in with her "Client check-ins"
 * switch off only wakes the app. A client's photo of herself (`avatar`, D177) always only wakes the app: no alert. The item's kind decides that and never reaches the payload. An answer through a form
 * link (FORMS-B, kind `form`, or `intake` from a health-form link) rings like a health form: the same alert, never the
 * client or the form.
 */
export async function handleInboxItemCreated(deps: Deps, ownerUid: string, itemId: string, kind?: InboxItemDoc['kind']): Promise<void> {
  await notifyOwner(deps, ownerUid, { kind: 'mailbox', id: itemId }, kind ? { mailboxKind: kind } : {});
}
