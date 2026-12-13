// Cascade deletes (D30, docs/11 section 8). Two entry points: one client's server data, and a whole account. Both are
// idempotent and safe to run again, because a job re-runs an interrupted account deletion.
//
// What they NEVER touch: the registration counter and its ledger when a CLIENT is deleted (deleting never returns a
// free slot, D42). A deleted ACCOUNT removes the ledger with everything else (ASSUMPTION-18: no tombstone is kept).

import type { DocumentReference, Query } from 'firebase-admin/firestore';

import type { Deps } from '../app/Deps.js';
import { recordAudit } from './audit.js';
import { clearAttempt } from './bookingAttempts.js';
import { sendBookingEmail } from './bookingEmails.js';
import { consentPagesPrefix } from './consentPages.js';
import type { AccountDoc, BookingDoc, InboxItemDoc, PublicProfileDoc } from './docs.js';
import { C } from './docs.js';
import { dataOf, refs, ts } from './store.js';

const BATCH = 400;
/** SEC-08: documents read in one `getAll` (and bookings handled together) by a client deletion. */
const READ_BATCH = 100;

export async function deleteRefs(deps: Deps, targets: readonly DocumentReference[]): Promise<number> {
  for (let start = 0; start < targets.length; start += BATCH) {
    const batch = deps.db.batch();
    for (const target of targets.slice(start, start + BATCH)) batch.delete(target);
    await batch.commit();
  }
  return targets.length;
}

async function refsOf(query: Query): Promise<DocumentReference[]> {
  return (await query.get()).docs.map((doc) => doc.ref);
}

export interface ClientDataTarget {
  phoneHash?: string | undefined;
  bookingIds?: readonly string[] | undefined;
  portalClientRef?: string | undefined;
  /** D188: the form and consent links her app made for this client (the server never knows whose a link is). */
  formLinkIds?: readonly string[] | undefined;
}

export interface ClientDataCounts {
  bookings: number;
  mailboxItems: number;
  requests: number;
  waitlist: number;
  portals: number;
  contacts: number;
  formLinks: number;
}

/**
 * Removes what the server holds about one client of one professional: her bookings, the sealed items tied to them,
 * reschedule requests, waitlist entries, portal, a note of a paused try and the contact row; D188: the form and consent
 * links she made for the client, with every sealed item they brought (answers, photos, files, signatures) and their
 * Storage objects. A visit still to come is
 * e-mailed to the client first (`deletionNotice`, J4 step 6). Owner-scoped: ids that are not hers are ignored.
 */
export async function deleteClientData(deps: Deps, ownerUid: string, target: ClientDataTarget): Promise<ClientDataCounts> {
  const r = refs(deps.db);
  const counts: ClientDataCounts = { bookings: 0, mailboxItems: 0, requests: 0, waitlist: 0, portals: 0, contacts: 0, formLinks: 0 };

  const bookings = new Map<string, BookingDoc>();
  // Her trusted devices (verify-fallback) go too: by the e-mail of any booking removed here, and by her phone.
  const emailHashes = new Set<string>();
  if (target.phoneHash) {
    const found = await r.bookings().where('ownerUid', '==', ownerUid).where('phoneHash', '==', target.phoneHash).get();
    found.docs.forEach((doc) => {
      const data = doc.data() as BookingDoc;
      bookings.set(doc.id, data);
      if (data.emailHash) emailHashes.add(data.emailHash);
    });
  }
  // SEC-08: the named bookings in one read per 100 ids, not one round trip each.
  const named = [...new Set(target.bookingIds ?? [])];
  for (let start = 0; start < named.length; start += READ_BATCH) {
    const docs = await deps.db.getAll(...named.slice(start, start + READ_BATCH).map((id) => r.booking(id)));
    for (const doc of docs) {
      const data = doc.data() as BookingDoc | undefined;
      if (doc.exists && data?.ownerUid === ownerUid) {
        bookings.set(doc.id, data);
        if (data.emailHash) emailHashes.add(data.emailHash);
      }
    }
  }
  await tellClientOfDeletedVisits(deps, [...bookings.values()]);
  const bookingIds = new Set(bookings.keys());
  const devices = r.trustedDevices().where('ownerUid', '==', ownerUid);
  for (const emailHash of emailHashes) {
    await deleteRefs(deps, await refsOf(devices.where('emailHash', '==', emailHash)));
  }
  if (target.phoneHash) await deleteRefs(deps, await refsOf(devices.where('phoneHash', '==', target.phoneHash)));

  // SEC-08: per group of bookings, every read at once (items, reschedule requests, idempotency rows), then the
  // Storage objects and one batched delete. The booking goes in the same batch as what hangs on it.
  const ids = [...bookingIds];
  for (let start = 0; start < ids.length; start += READ_BATCH) {
    const group = ids.slice(start, start + READ_BATCH);
    const [itemSets, requests, idempotencySets] = await Promise.all([
      Promise.all(group.map((id) => r.inboxItems(ownerUid).where('bookingId', '==', id).get())),
      deps.db.getAll(...group.map((id) => r.rescheduleRequest(id))),
      Promise.all(group.map((id) => refsOf(deps.db.collection(C.idempotency).where('bookingId', '==', id))))
    ]);
    const items = itemSets.flatMap((set) => set.docs);
    await Promise.all(
      items.map((item) => (item.data() as InboxItemDoc).storagePath).filter((path): path is string => !!path).map((path) => deps.blobs.delete(path))
    );
    const existingRequests = requests.filter((request) => request.exists).map((request) => request.ref);
    await deleteRefs(deps, [...items.map((item) => item.ref), ...existingRequests, ...idempotencySets.flat(), ...group.map((id) => r.booking(id))]);
    counts.mailboxItems += items.length;
    counts.requests += existingRequests.length;
    counts.bookings += group.length;
  }

  if (target.phoneHash) {
    counts.waitlist = await deleteRefs(
      deps,
      await refsOf(r.waitlist().where('ownerUid', '==', ownerUid).where('phoneHash', '==', target.phoneHash))
    );
    // JOURNEY-07 (SV-03): a note that this client tried to book while paused goes with her.
    await clearAttempt(deps, ownerUid, target.phoneHash);
    const contact = r.contact(ownerUid, target.phoneHash);
    if ((await contact.get()).exists) {
      await contact.delete();
      counts.contacts = 1;
    }
  }
  for (const linkId of new Set(target.formLinkIds ?? [])) {
    // Owner-scoped: an id that is not hers (or no longer exists) only clears items of hers that name it.
    const items = await r.inboxItems(ownerUid).where('formLinkId', '==', linkId).get();
    for (const item of items.docs) {
      const data = item.data() as InboxItemDoc;
      if (data.storagePath) await deps.blobs.delete(data.storagePath);
      await item.ref.delete();
      counts.mailboxItems += 1;
    }
    const link = await r.formLink(linkId).get();
    if (link.exists && (link.data() as { ownerUid?: string }).ownerUid === ownerUid) {
      await link.ref.delete();
      counts.formLinks += 1;
    }
  }
  if (target.portalClientRef) {
    counts.portals = await deleteRefs(
      deps,
      await refsOf(r.portals().where('ownerUid', '==', ownerUid).where('clientRef', '==', target.portalClientRef))
    );
  }
  await recordAudit(deps, { kind: 'clientDataDeleted', uid: ownerUid });
  deps.log.info('client.deleted', { ownerUid, bookings: counts.bookings, envelopes: counts.mailboxItems, formLinks: counts.formLinks });
  return counts;
}

/**
 * Removes everything under one professional's uid, the account last, and her Auth user. The account document carries
 * `deletion.requestedAt` from the first step, so an interrupted run is found and finished by the cleanup job.
 */
/**
 * J4 step 6 (SV-04): which deleted visits the client is told about, and how: a confirmed visit still to come is
 * cancelled ("bookingCancelled", with her booking page), a request still waiting for her is declined
 * ("bookingDeclined"). An unverified request (WhatsApp, D58) was never e-mailed, so it is not now either; a visit that
 * has started, or one already cancelled, declined or closed, needs no word. Pure: `now` is a parameter.
 */
export function deletionNotice(
  booking: Pick<BookingDoc, 'status' | 'startsAt' | 'verification'> & { client: { email?: string } },
  now: number
): 'bookingCancelled' | 'bookingDeclined' | null {
  if (!booking.client.email || booking.startsAt.toMillis() <= now) return null;
  if (booking.status === 'confirmed') return 'bookingCancelled';
  if (booking.status === 'pendingApproval' && booking.verification !== 'whatsapp') return 'bookingDeclined';
  return null;
}

/**
 * She deleted a client (`deleteClientServerData`): every visit of that client still to come disappears with the data,
 * so the client is told before it does (J4 step 6), with her booking page instead of a link that is about to stop
 * working. Best effort per e-mail, like every booking e-mail: a failed send never blocks the deletion she asked for.
 */
async function tellClientOfDeletedVisits(deps: Deps, bookings: readonly BookingDoc[]): Promise<void> {
  const now = deps.now();
  const names = new Map<string, string>();
  for (const booking of bookings) {
    const template = deletionNotice(booking, now);
    if (template === null) continue;
    if (!names.has(booking.slug)) {
      names.set(booking.slug, dataOf<PublicProfileDoc>(await refs(deps.db).profile(booking.slug).get())?.displayName ?? '');
    }
    await sendBookingEmail(deps, { template, booking, professionalName: names.get(booking.slug) ?? '', linkToPage: true });
  }
}

/** ENTRY-04: a visit the account deletion cancels for a client: confirmed and not started yet. */
export function cancelledByDeletion(booking: Pick<BookingDoc, 'status' | 'startsAt'>, now: number): boolean {
  return booking.status === 'confirmed' && booking.startsAt.toMillis() > now;
}

/** Her bookings whose client would turn up to a closed door if the account went now (`cancelledByDeletion`). */
export async function upcomingConfirmedBookings(deps: Deps, uid: string): Promise<{ id: string; data: BookingDoc }[]> {
  const now = deps.now();
  const found = await refs(deps.db).bookings().where('ownerUid', '==', uid).where('status', '==', 'confirmed').get();
  return found.docs
    .map((doc) => ({ id: doc.id, data: doc.data() as BookingDoc }))
    .filter((booking) => cancelledByDeletion(booking.data, now));
}

/**
 * ENTRY-04: before the cascade, every confirmed visit still to come is cancelled and its client told by e-mail
 * (`bookingCancelledClosed`: no link, her page and the links go with the account). Marked `cancelledByPro` first, so
 * a deletion that runs again never e-mails twice. Best effort per e-mail; returns how many visits were cancelled.
 */
export async function cancelUpcomingForDeletion(deps: Deps, uid: string): Promise<number> {
  const upcoming = await upcomingConfirmedBookings(deps, uid);
  if (upcoming.length === 0) return 0;
  const r = refs(deps.db);
  const now = ts(deps.now());
  const names = new Map<string, string>();
  for (const booking of upcoming) {
    await r.booking(booking.id).update({
      status: 'cancelledByPro', cancelledBy: 'professional', cancelledAt: now, isLateCancellation: false, updatedAt: now
    });
    if (!names.has(booking.data.slug)) {
      names.set(booking.data.slug, dataOf<PublicProfileDoc>(await r.profile(booking.data.slug).get())?.displayName ?? '');
    }
    await sendBookingEmail(deps, {
      template: 'bookingCancelledClosed',
      booking: booking.data,
      professionalName: names.get(booking.data.slug) ?? '',
      linkToPage: true
    });
  }
  deps.log.info('account.deletionCancelled', { ownerUid: uid, count: upcoming.length });
  return upcoming.length;
}

export async function cascadeDeleteAccount(deps: Deps, uid: string): Promise<void> {
  const r = refs(deps.db);
  const db = deps.db;
  const account = dataOf<AccountDoc>(await r.account(uid).get());
  if (account && !account.deletion.requestedAt) {
    await r.account(uid).update({ 'deletion.requestedAt': ts(deps.now()), updatedAt: ts(deps.now()) });
  }

  const byOwner = (collection: string): Query => db.collection(collection).where('ownerUid', '==', uid);
  const slugClaims = await refsOf(byOwner('slugs'));
  const slugNames = new Set<string>(slugClaims.map((ref) => ref.id));
  if (account?.slug) slugNames.add(account.slug);

  // Sealed items first: their Storage objects are listed by prefix as well, so an orphan cannot survive.
  let page: string | undefined;
  do {
    const listed = await deps.blobs.list(`inbox/${uid}/`, page);
    for (const path of listed.paths) await deps.blobs.delete(path);
    page = listed.next;
  } while (page);
  // D229: the pages of her consent documents.
  do {
    const listed = await deps.blobs.list(consentPagesPrefix(uid), page);
    for (const path of listed.paths) await deps.blobs.delete(path);
    page = listed.next;
  } while (page);

  for (const collection of ['bookings', 'holds', 'portal', 'rescheduleRequests', 'waitlist', 'contacts', 'idempotency', 'trustedDevices', 'lapsedLinks', 'bookingAttempts', 'formLinks', 'keyRequests']) {
    await deleteRefs(deps, await refsOf(byOwner(collection)));
  }
  await deleteRefs(deps, [r.availability(uid), r.intakeForm(uid), r.businessLocation(uid), r.calendarLock(uid), r.pagePreview(uid)]);
  await deleteRefs(deps, [...slugNames].flatMap((slug) => [r.profile(slug), r.slug(slug)]));
  await db.recursiveDelete(db.collection('inbox').doc(uid));
  await db.recursiveDelete(db.collection('devices').doc(uid));
  await db.recursiveDelete(r.account(uid));

  try {
    await deps.auth.deleteUser(uid);
  } catch (error) {
    if ((error as { code?: unknown }).code !== 'auth/user-not-found') throw error;
  }
  await recordAudit(deps, { kind: 'accountDeleted', uid });
  deps.log.info('account.deleted', { ownerUid: uid });
}
