// Key requests (D343, D346): the shapes the functions hand out, and when a request still counts. Pure where it can be.

import { createHash } from 'node:crypto';

import { iso } from '../contracts/common.js';
import { base64url, fromBase64url } from './crypto.js';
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

const COMMITMENT_TAG = 'BelloHub key request commitment v1';

/**
 * D348: SHA-256(tag ‖ publicKey ‖ nonce) over the raw bytes (32 each), base64url. The server checks it at reveal as a
 * courtesy; the check that protects her is the one her joined device makes against the commitment it kept itself.
 */
export function keyRequestCommitment(publicKey: string, nonce: string): string {
  const key = fromBase64url(publicKey);
  const value = fromBase64url(nonce);
  if (key?.length !== 32 || value?.length !== 32) throw new Error('keyRequestCommitment: 32-byte values expected');
  return base64url(createHash('sha256').update(COMMITMENT_TAG, 'ascii').update(key).update(value).digest());
}

/** One open request as her other devices see it (K7): the key and random value only once revealed (D348). */
export function pendingView(id: string, doc: KeyRequestDoc) {
  return {
    requestId: id,
    deviceId: doc.deviceId,
    model: doc.model,
    signedInWith: doc.signedInWith,
    commitment: doc.commitment,
    ...(doc.approverDeviceId ? { joinedBy: doc.approverDeviceId } : {}),
    ...(doc.publicKey && doc.nonce ? { publicKey: doc.publicKey, nonce: doc.nonce } : {}),
    createdAt: iso(ms(doc.createdAt)),
    expiresAt: iso(ms(doc.expiresAt))
  };
}
