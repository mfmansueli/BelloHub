import type { Deps } from '../app/Deps.js';
import type { InboxItemDoc } from '../lib/docs.js';
import { notifyOwner } from '../push/notifyOwner.js';

/**
 * A sealed item arrived (docs/06 section 3.5, D67): a generic alert that names the event only ("Something new from a
 * client") and wakes the app to open the item; her quiet hours hold it, and a check-in with her "Client check-ins"
 * switch off only wakes the app. The item's kind decides that and never reaches the payload.
 */
export async function handleInboxItemCreated(deps: Deps, ownerUid: string, itemId: string, kind?: InboxItemDoc['kind']): Promise<void> {
  await notifyOwner(deps, ownerUid, { kind: 'mailbox', id: itemId }, kind ? { mailboxKind: kind } : {});
}
