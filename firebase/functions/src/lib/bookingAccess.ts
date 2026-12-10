import type { DocumentReference, Firestore } from 'firebase-admin/firestore';

import { MAX_MANAGE_TOKENS_PER_BOOKING } from '../config/limits.js';
import { base64url, keyedDigest, sha256Hex } from './crypto.js';
import type { BookingDoc, LapsedLinkDoc } from './docs.js';
import { ACTIVE_BOOKING_STATUSES } from './docs.js';
import { AppError } from './errors.js';
import type { Reader } from './store.js';
import { dataOf, ms, refs } from './store.js';

export interface TokenBooking {
  id: string;
  ref: DocumentReference;
  data: BookingDoc;
}

export function tokenHash(token: string): string {
  return sha256Hex(`manage:${token}`);
}

/**
 * The booking a manage token opens (docs/06 section 5): the token's SHA-256 is looked up, the token itself is never
 * stored. Valid until the visit ends + 7 days (`purgeAt`), after which the booking is gone anyway.
 * Unknown tokens are NOT_FOUND; a known one past its time is TOKEN_EXPIRED with `details.slug`, her public address
 * (WEB-05: the page offers "Book with {name}"), also once the booking was purged (`lapsedLinks`).
 */
export async function findBookingByToken(reader: Reader, db: Firestore, token: string, now: number): Promise<TokenBooking> {
  const hash = tokenHash(token);
  const result = await reader.query(refs(db).bookings().where('manageTokenHashes', 'array-contains', hash).limit(1));
  const snapshot = result.docs[0];
  if (!snapshot) {
    const lapsed = dataOf<LapsedLinkDoc>(await reader.doc(refs(db).lapsedLink(hash)));
    if (lapsed && now < ms(lapsed.expiresAt)) throw new AppError('TOKEN_EXPIRED', { slug: lapsed.slug });
    throw new AppError('NOT_FOUND');
  }
  const data = snapshot.data() as BookingDoc;
  if (now >= ms(data.purgeAt)) throw new AppError('TOKEN_EXPIRED', { slug: data.slug });
  return { id: snapshot.id, ref: snapshot.ref, data };
}

/**
 * The manage token the professional's app gets for a booking (`mintManageLink`): 128 bits derived from the pepper, the
 * booking id and the instant it was minted, in the same 22-character form as a random token. Only its hash is stored;
 * deriving it again from `ownerLinkMintedAt` is what makes the call idempotent for a while without keeping the token.
 * Unguessable without the pepper (Secret Manager, never rotated).
 */
export function ownerLinkToken(pepper: string, bookingId: string, mintedAtMs: number): string {
  return base64url(keyedDigest(pepper, 'ownerManageLink', `${bookingId}|${mintedAtMs}`).subarray(0, 16));
}

/**
 * WEB-03: whether her app may get the client's link for this booking now (`mintManageLink`): a request until the visit
 * ends, a confirmed or completed visit until its links lapse (`purgeAt`), so a message after the visit (check-in,
 * aftercare, "come back") opens the client's own page. Cancelled, declined and missed visits never.
 */
export function canMintLink(booking: Pick<BookingDoc, 'status' | 'endsAt' | 'purgeAt'>, now: number): boolean {
  if (now >= ms(booking.purgeAt)) return false;
  if (booking.status === 'confirmed' || booking.status === 'completed') return true;
  return ACTIVE_BOOKING_STATUSES.includes(booking.status) && now < ms(booking.endsAt);
}

/**
 * RECORDS-TREATMENT-03: whether the client's check-in page (Cl-5) is open for this booking now: after a visit that took
 * place (confirmed or completed, also one she added by hand) has ended, until its links lapse at `purgeAt` (the end
 * plus seven days). Before the visit ends, and for cancelled, declined and missed visits, it is closed.
 */
export function checkInAvailable(booking: Pick<BookingDoc, 'status' | 'endsAt' | 'purgeAt'>, now: number): boolean {
  if (booking.status !== 'confirmed' && booking.status !== 'completed') return false;
  return now >= ms(booking.endsAt) && now < ms(booking.purgeAt);
}

/** SEC-09: an unverified request (WhatsApp, D58) she has not answered yet: nobody proved the phone or the address. */
export function unproven(booking: Pick<BookingDoc, 'status' | 'verification'>): boolean {
  return booking.status === 'pendingApproval' && booking.verification === 'whatsapp';
}

/** The hashes after adding one: at most five tokens stay valid, the oldest is dropped (findBookings mints more). */
export function withNewTokenHash(hashes: readonly string[], newHash: string): string[] {
  return [...hashes, newHash].slice(-MAX_MANAGE_TOKENS_PER_BOOKING);
}
