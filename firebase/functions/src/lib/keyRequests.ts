// Key requests (D343, D346): the shapes the functions hand out, and when a request still counts. Pure where it can be.

import { iso } from '../contracts/common.js';
import type { KeyRequestDoc } from './docs.js';
import { ms } from './store.js';

/** The status the app sees: a pending request past its 10 minutes is `expired` before the cleanup job deletes it. */
export function keyRequestStatus(doc: Pick<KeyRequestDoc, 'status' | 'expiresAt'>, now: number): 'pending' | 'approved' | 'refused' | 'expired' {
  if (doc.status === 'pending' && ms(doc.expiresAt) <= now) return 'expired';
  return doc.status;
}

/** An open request: pending and inside its 10 minutes. */
export function isOpen(doc: Pick<KeyRequestDoc, 'status' | 'expiresAt'>, now: number): boolean {
  return keyRequestStatus(doc, now) === 'pending';
}

/** How the session signed in, from the ID token (never from the request): the words K7 shows. */
export function signedInWith(provider: string | undefined): KeyRequestDoc['signedInWith'] {
  if (provider === 'apple.com' || provider === 'phone') return provider;
  return 'other';
}

/** One open request as her other devices see it (K7). */
export function pendingView(id: string, doc: KeyRequestDoc) {
  return {
    requestId: id,
    deviceId: doc.deviceId,
    model: doc.model,
    signedInWith: doc.signedInWith,
    publicKey: doc.publicKey,
    createdAt: iso(ms(doc.createdAt)),
    expiresAt: iso(ms(doc.expiresAt))
  };
}
