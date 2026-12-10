// The one place a booking is made: createBooking (a new client), rebook (a returning one) and the waitlist offer all go
// through it. One Firestore transaction (D32) decides pause, no-show action, the free-registration branch (D42) and
// the slot, and writes the booking. See calendar.ts for how two simultaneous callers cannot both win.

import type { Transaction } from 'firebase-admin/firestore';
import { FieldValue } from 'firebase-admin/firestore';

import type { Deps } from '../app/Deps.js';
import { MAX_PENDING_UNVERIFIED_PER_CONTACT, MAX_PENDING_UNVERIFIED_PER_IP, RATE } from '../config/limits.js';
import type { LocaleId } from '../contracts/common.js';
import { iso } from '../contracts/common.js';
import { notifyOwner } from '../push/notifyOwner.js';
import { tokenHash, withNewTokenHash } from './bookingAccess.js';
import { bookingAttemptId, writeAttempt } from './bookingAttempts.js';
import { sendBookingEmail } from './bookingEmails.js';
import type { OfferInput } from './calendar.js';
import { bookedOffer, bumpCalendarLock, checkSlot, loadCalendar, readCalendarLock, resolveOffer, timingFields } from './calendar.js';
import { noShowState, withEmailHash, writeContact, writeRegistration } from './contacts.js';
import { sha256Hex } from './crypto.js';
import type { BookingAttemptDoc, BookingDoc, ContactDoc, IdempotencyDoc, WaitlistDoc } from './docs.js';
import { ACTIVE_BOOKING_STATUSES } from './docs.js';
import { emailHashOf, peekEmailProof, phoneHashOf, proofHash, useEmailProof } from './emailProof.js';
import { AppError } from './errors.js';
import { findHoldsByKey, holdKeyHash } from './holds.js';
import { consumeRate, consumeRates } from './rateLimit.js';
import { newReference, requestExpiry, verifiedRequestExpiry } from './unverifiedRequests.js';
import { issueTrustedDevice, peekTrustedDevice, useTrustedDevice } from './trustedDevices.js';
import type { NoShowPolicy } from './rules.js';
import { approvalReason, approvalShown, homeVisitFor, isPausedFor, purgeAtFor } from './rules.js';
import { dataOf, ms, msOpt, refs, ts, txReader } from './store.js';
import { runTransaction } from './tx.js';

export interface BookingClient {
  name: string;
  phone: string;
  email?: string | undefined;
  locale: LocaleId;
}

export type Proof =
  /** A phone ID token, already verified by the caller against `client.phone`. */
  | { kind: 'phone' }
  /** An email proof from verifyEmailCode, checked and consumed inside the transaction. */
  | { kind: 'email'; proof: string }
  /**
   * The caller holds a manage or portal token of a booking of this client (rebook). The client comes from the server,
   * not from what was typed; `phoneUnproven` carries over from the booking the token opens (D82).
   */
  | { kind: 'token'; phoneUnproven?: boolean }
  /** A trusted-device token for this page and `client.email` (returning client, verify-fallback item 2). */
  | { kind: 'device'; token: string }
  /** No proof: the client confirms with the professional on WhatsApp. Always a request, flagged unverified. */
  | { kind: 'whatsapp' };

export interface CreateBookingRequest {
  slug: string;
  offer: OfferInput;
  startsAt: number;
  client: BookingClient;
  note?: string | undefined;
  /** D116: the client's "At your home" choice (a `both` page), or an earlier booking's on Book again. */
  atClientHome?: boolean | undefined;
  idempotencyKey: string;
  holdKey?: string | undefined;
  origin: BookingDoc['origin'];
  proof: Proof;
  /** Rate limit subjects. */
  ipHash: string;
}

export type BookingOutcome =
  | {
      status: 'confirmed' | 'pendingApproval';
      bookingId: string;
      manageToken: string;
      startsAt: string;
      endsAt: string;
      timeZoneID: string;
      serviceName: string;
      emailSent: boolean;
      reference?: string;
      requestExpiresAt?: string;
      approval?: 'newClient' | 'personal';
      deviceToken?: string;
      deviceTokenExpiresAt?: string;
      atClientHome?: true;
    }
  | { status: 'slotTaken'; alternatives: string[] }
  | { status: 'paused'; pausedUntil?: string; cause?: 'noShows' };

type TxResult =
  | { kind: 'done'; outcome: BookingOutcome; attempt?: { id: string; pushes: boolean } }
  | { kind: 'created'; booking: BookingDoc; bookingId: string; professionalName: string; replay: boolean };

const NO_NO_SHOW_POLICY: NoShowPolicy = { isOn: false, limit: 3, action: 'tell', lateCancelCounts: false, countingMonths: 12 };

export async function createBookingCore(deps: Deps, request: CreateBookingRequest): Promise<BookingOutcome> {
  const r = refs(deps.db);
  const claim = await r.slug(request.slug).get();
  if (!claim.exists) throw new AppError('NOT_FOUND');
  const ownerUid = (claim.data() as { ownerUid: string }).ownerUid;

  const now = deps.now();
  const phoneHash = phoneHashOf(deps.pepper, request.client.phone);
  // The caller's own address pays for every attempt; the phone and the professional only once the proof looks real,
  // so a stranger with made-up proofs cannot use up a client's or a professional's allowance.
  await consumeRate(deps, 'createBookingIp', request.ipHash, RATE.createBookingIp);
  const proof = request.proof;
  const email = request.client.email ?? '';
  if (proof.kind === 'email') {
    await peekEmailProof(deps.db, deps.pepper, proof.proof, email, { slug: request.slug, purpose: 'booking' }, now);
  } else if (proof.kind === 'device') {
    await peekTrustedDevice(deps.db, deps.pepper, proof.token, request.slug, email, now);
  } else if (proof.kind === 'whatsapp') {
    // Nothing is proven, so every subject pays: the caller, the address, the phone and the professional's day.
    await consumeRates(deps, [
      { scope: 'unverifiedIp', subject: request.ipHash, rate: RATE.unverifiedIp },
      { scope: 'unverifiedEmail', subject: emailHashOf(deps.pepper, email), rate: RATE.unverifiedEmail },
      { scope: 'unverifiedPhone', subject: phoneHash, rate: RATE.unverifiedPhone },
      { scope: 'unverifiedOwner', subject: ownerUid, rate: RATE.unverifiedOwnerDay }
    ]);
  }
  await consumeRates(deps, [
    { scope: 'createBookingPhone', subject: phoneHash, rate: RATE.createBookingPhone },
    { scope: 'createBookingOwner', subject: ownerUid, rate: RATE.createBookingOwnerDay }
  ]);

  const manageToken = deps.random.token();
  const idemKey = sha256Hex(`idem:${request.slug}:${request.idempotencyKey}`);
  const fingerprint = sha256Hex(
    JSON.stringify([
      request.offer.serviceId,
      [...(request.offer.addOnIds ?? [])].sort(),
      // D183: only with options, so a key made before options keeps its fingerprint.
      ...((request.offer.optionIds ?? []).length > 0 ? [['options', ...[...(request.offer.optionIds ?? [])].sort()]] : []),
      request.offer.guests ?? 0,
      request.startsAt,
      request.client.phone,
      // D116: only when asked, so a key made before home visits keeps its fingerprint.
      ...(request.atClientHome === true ? ['atClientHome'] : [])
    ])
  );
  const holdHash = request.holdKey ? holdKeyHash(request.holdKey) : undefined;
  const emailHash = request.client.email ? emailHashOf(deps.pepper, request.client.email) : undefined;

  const result = await runTransaction(deps.db, async (tx): Promise<TxResult> => {
    const reader = txReader(tx);

    // ---- reads (a Firestore transaction reads everything before it writes) ----
    const calendar = await loadCalendar(reader, deps.db, request.slug);
    if (!calendar) throw new AppError('NOT_FOUND');
    const idem = dataOf<IdempotencyDoc>(await reader.doc(r.idempotency(idemKey)));
    if (idem) {
      if (idem.fingerprint !== fingerprint) throw new AppError('CONFLICT');
      return replay(deps, tx, idem, request, now, manageToken, calendar.profile.displayName);
    }

    const releaseProof =
      proof.kind === 'email'
        ? await useEmailProof(tx, deps.db, deps.pepper, proof.proof, email, { slug: request.slug, purpose: 'booking' }, now)
        : proof.kind === 'device'
          ? await useTrustedDevice(tx, deps.db, deps.pepper, proof.token, request.slug, email, now)
          : undefined;
    if (proof.kind === 'whatsapp') {
      await refusePendingUnverified(reader, deps, ownerUid, { phoneHash, emailHash, ipHash: request.ipHash }, now);
    }
    const contact = dataOf<ContactDoc>(await reader.doc(r.contact(ownerUid, phoneHash)));
    await readCalendarLock(tx, deps.db, ownerUid);
    const ownHolds = request.holdKey ? await findHoldsByKey(reader, deps.db, ownerUid, request.holdKey) : [];
    const waitlistIds = [...new Set(ownHolds.map((hold) => hold.data.waitlistId).filter((id): id is string => !!id))];
    const waitlistDocs = await Promise.all(waitlistIds.map((id) => reader.doc(r.waitlistEntry(id))));

    const { profile, availability, account } = calendar;
    const offer = resolveOffer(profile, request.offer);
    const homeVisit = homeVisitFor(profile.visitMode, request.atClientHome, request.origin === 'rebook');
    if (homeVisit === 'refused') throw new AppError('INVALID_ARGUMENT', { fields: ['atClientHome'] });
    const noShowPolicy = availability?.noShow ?? NO_NO_SHOW_POLICY;

    // ---- who this is (D82, SEC-05): a typed phone is a hint, never an identity ----
    // The page acts on what it knows about the phone (one of her clients, missed visits, a stop) only when this call
    // proves it: an SMS code proves the phone; an e-mail code or a trusted device proves an address she already has for
    // this client. Otherwise the visitor is answered as a new client, whatever the phone is, so no answer reveals
    // anything about the person behind a number. She still sees the match in the app (`phoneUnproven`, the no-show flag).
    const emailMatches =
      emailHash !== undefined && (proof.kind === 'email' || proof.kind === 'device') && (contact?.emailHashes ?? []).includes(emailHash);
    const proven = proof.kind === 'phone' || (proof.kind === 'token' && proof.phoneUnproven !== true) || emailMatches;
    const known = proven ? contact : undefined;
    const registeredBefore = contact?.registered ?? false;
    const noShow = noShowState(noShowPolicy, known, now);
    const noShowAction = noShowPolicy.isOn ? noShowPolicy.action : undefined;

    // ---- pause ----
    const pausedUntil = msOpt(profile.booking.pausedUntil);
    const pagePaused = !profile.booking.acceptingBookings || (pausedUntil !== undefined && pausedUntil > now);
    if (
      isPausedFor({
        acceptingBookings: profile.booking.acceptingBookings,
        pausedUntil,
        now,
        noShowAction,
        noShowLimitReached: noShow.limitReached,
        onlineBookingStopped: known?.onlineBookingStopped ?? false
      })
    ) {
      const showDate = pagePaused && pausedUntil !== undefined && pausedUntil > now;
      // JOURNEY-20: the page explains missed appointments only when they are the cause; a client she stopped by hand
      // (or a page paused for everyone) is never told about missed visits.
      const noShows = !pagePaused && !(known?.onlineBookingStopped ?? false);
      // JOURNEY-07 (SV-03): a client she paused tried; she gets a note of it (one per client) when the try carries a
      // proof. A WhatsApp try proves nothing, so a stranger cannot fill her list; a page paused for everyone is hers.
      const clientPaused = !pagePaused && proof.kind !== 'whatsapp';
      const attempt = clientPaused
        ? writeAttempt(
            tx,
            deps,
            dataOf<BookingAttemptDoc>(await reader.doc(r.bookingAttempt(bookingAttemptId(ownerUid, phoneHash)))),
            {
              ownerUid,
              phoneHash,
              client: { name: request.client.name, phone: request.client.phone },
              cause: noShows ? 'noShows' : 'stopped',
              serviceName: offer.serviceName,
              startsAt: request.startsAt
            },
            now
          )
        : undefined;
      return {
        kind: 'done',
        outcome: {
          status: 'paused',
          ...(showDate ? { pausedUntil: iso(pausedUntil) } : {}),
          ...(noShows ? { cause: 'noShows' as const } : {})
        },
        ...(attempt ? { attempt } : {})
      };
    }

    // ---- the slot ----
    const check = await checkSlot(reader, deps.db, calendar, request.startsAt, offer, now, {
      ownHoldKeyHash: holdHash
    });
    if (!check.free) {
      return { kind: 'done', outcome: { status: 'slotTaken', alternatives: check.alternatives.map(iso) } };
    }

    if (proof.kind === 'whatsapp' && !profile.whatsappE164) {
      // The fallback exists only when she has a public WhatsApp number to confirm with.
      throw new AppError('NOT_ALLOWED');
    }

    // ---- the decision (D13, D15, D42, D61) ----
    const decided = approvalReason({
      confirmNewClients: profile.booking.requiresApproval,
      isNewClient: !(known?.registered ?? false),
      holdNewClients: account.holdNewClients === true,
      noShowAction,
      noShowLimitReached: noShow.limitReached
    });
    // A phone already registered never counts again (D42), so an unproven one she already has waits as a new client to
    // confirm rather than behind the plan; the visitor is shown the same either way (approvalShown).
    const reason = decided === 'freeRegistrationsUsed' && registeredBefore ? 'newClient' : decided;
    if (proof.kind === 'device' && (reason !== null || noShow.limitReached)) {
      // A trusted device skips the code only for a booking confirmed at once; anything she must look at goes back to
      // the code, so an approval is never decided on an old proof.
      throw new AppError('VERIFICATION_REQUIRED');
    }
    const unverified = proof.kind === 'whatsapp';
    const status = reason || unverified ? 'pendingApproval' : 'confirmed';

    // ---- writes ----
    const endsAt = request.startsAt + offer.durationMinutes * 60_000;
    const bookingRef = r.bookings().doc();
    const booking: BookingDoc = {
      schemaVersion: 1,
      ownerUid,
      // D62-10: the current address, also when the call came through one she left.
      slug: calendar.slug,
      status,
      ...(reason ? { pendingReason: reason } : {}),
      serviceId: offer.serviceId,
      serviceName: offer.serviceName,
      durationMinutes: offer.durationMinutes,
      // D183, D184: the options (with the minutes and price she published) and a package's terms, never the client's.
      ...bookedOffer(offer),
      // D56: the shape of the visit is kept with it, so editing the service later never moves what is booked.
      ...timingFields(offer.timing),
      addOns: offer.addOns,
      guestCount: offer.guests,
      startsAt: ts(request.startsAt),
      endsAt: ts(endsAt),
      timeZoneID: availability?.timeZoneID ?? profile.timeZoneID,
      client: {
        name: request.client.name,
        phone: request.client.phone,
        ...(request.client.email ? { email: request.client.email } : {}),
        locale: request.client.locale
      },
      phoneHash,
      ...(request.client.email ? { emailHash: emailHashOf(deps.pepper, request.client.email) } : {}),
      ...(request.note ? { note: request.note } : {}),
      // D116: only the fact; she asks the client for the address herself, so no address is ever stored.
      ...(homeVisit ? { atClientHome: true as const } : {}),
      manageTokenHashes: [tokenHash(manageToken)],
      // Booking through a link she sent from the waitlist is a waitlist booking.
      // A waitlist offer makes a waitlist booking; a suggested time (no waitlist entry) keeps the request's origin.
      origin: ownHolds.some((hold) => hold.data.kind === 'offer' && hold.data.waitlistId) ? 'waitlist' : request.origin,
      // D47: the rules she published now apply to this booking for good; `rulesText` goes with them.
      policy: profile.policy,
      rulesText: profile.rulesText,
      noShowPolicy: { isOn: noShowPolicy.isOn, limit: noShowPolicy.limit, lateCancelCounts: noShowPolicy.lateCancelCounts },
      // JOURNEY-07 (SV-03): the app tells her that a client at her limit booked (whatever the limit's action).
      // D82: the flag is for her app, so it reads the phone's marks even when the page could not act on them.
      ...(noShowPolicy.isOn && noShowState(noShowPolicy, contact, now).limitReached ? { noShowLimitReached: true as const } : {}),
      // D82: nothing proved this phone is the client's (no SMS code, no e-mail she already has for it): the app asks
      // her before it files the visit under a client with that number.
      ...(proven ? {} : { phoneUnproven: true as const }),
      rescheduleCount: 0,
      createdAt: ts(now),
      updatedAt: ts(now),
      purgeAt: ts(purgeAtFor(endsAt)),
      ...(unverified
        ? {
            verification: 'whatsapp' as const,
            reference: newReference(deps.random),
            // SEC-06: one waiting unverified request per caller's address (its /64 for IPv6).
            requestIpHash: request.ipHash,
            pendingExpiresAt: ts(requestExpiry(now, request.startsAt))
          }
        : status === 'pendingApproval'
          ? { pendingExpiresAt: ts(verifiedRequestExpiry(now, request.startsAt)) }
          : {})
    };
    tx.create(bookingRef, booking);
    tx.create(r.idempotency(idemKey), {
      bookingId: bookingRef.id,
      ownerUid,
      fingerprint,
      ...(proof.kind === 'email' ? { proofHash: proofHash(proof.proof) } : {}),
      expiresAt: booking.purgeAt
    } satisfies IdempotencyDoc);

    if (status === 'confirmed') {
      // A confirmed booking from an unknown phone makes her a client of this professional: it counts toward the free
      // registrations at once (D42), keyed by the phone so the app's later reserveRegistration does not count twice.
      let registrationId = contact?.registrationId;
      if (!registeredBefore) {
        registrationId = `b_${deps.random.uuid().replaceAll('-', '')}`;
        writeRegistration(tx, r, ownerUid, registrationId, 'booking', now);
      }
      writeContact(
        tx,
        r,
        ownerUid,
        phoneHash,
        contact,
        {
          registered: true,
          ...(registrationId ? { registrationId } : {}),
          bookingCount: (contact?.bookingCount ?? 0) + 1,
          // D82: the address joins the client's only when this booking made her the client or proved the phone, so a
          // stranger's own address never becomes a key to someone else's record.
          ...(emailHash && proof.kind !== 'whatsapp' && (proven || !registeredBefore)
            ? { emailHashes: withEmailHash(contact?.emailHashes, emailHash) }
            : {})
        },
        now
      );
    }

    for (const hold of ownHolds) tx.delete(hold.snapshot.ref);
    waitlistDocs.forEach((snapshot) => {
      if (snapshot.exists) tx.update(snapshot.ref, { status: 'booked' } satisfies Partial<WaitlistDoc>);
    });
    releaseProof?.();
    bumpCalendarLock(tx, deps.db, ownerUid);
    return { kind: 'created', booking, bookingId: bookingRef.id, professionalName: profile.displayName, replay: false };
  });

  if (result.kind === 'done') {
    if (result.attempt?.pushes) await notifyOwner(deps, ownerUid, { kind: 'bookingAttempt', id: result.attempt.id });
    return result.outcome;
  }
  const { booking, bookingId } = result;
  // A replay was already emailed the first time. An unverified request is not emailed at all: the address is not
  // proven, and the server must not mail a stranger on anyone's word. She gets the link when it is approved.
  const emailSent =
    result.replay || booking.verification === 'whatsapp'
      ? false
      : await sendBookingEmail(deps, {
          template: booking.status === 'confirmed' ? 'bookingConfirmed' : 'bookingPending',
          booking,
          professionalName: result.professionalName,
          manageToken
        });
  // Item 2: a confirmed booking with a fresh code makes this browser a trusted device for this page and address.
  const device =
    !result.replay && proof.kind === 'email' && booking.status === 'confirmed' && request.client.email
      ? await issueTrustedDevice(deps, { ownerUid, slug: request.slug, email: request.client.email, phoneHash })
      : undefined;
  deps.log.info('booking.created', { bookingId, ownerUid, status: booking.status, kind: request.origin });
  return {
    status: booking.status as 'confirmed' | 'pendingApproval',
    bookingId,
    manageToken,
    startsAt: iso(ms(booking.startsAt)),
    endsAt: iso(ms(booking.endsAt)),
    timeZoneID: booking.timeZoneID,
    serviceName: booking.serviceName,
    emailSent,
    ...(booking.reference ? { reference: booking.reference } : {}),
    ...(booking.pendingExpiresAt && booking.status === 'pendingApproval'
      ? { requestExpiresAt: iso(ms(booking.pendingExpiresAt)) }
      : {}),
    ...(booking.pendingReason && booking.status === 'pendingApproval' ? { approval: approvalShown(booking.pendingReason) } : {}),
    ...(device ? { deviceToken: device.token, deviceTokenExpiresAt: iso(device.expiresAt) } : {}),
    ...(booking.atClientHome ? { atClientHome: true as const } : {})
  };
}

/**
 * The same request again (a lost response, a double tap): the same booking, with one more valid token. A replay hands
 * out a manage token, so it must show the verification the booking was made with: a phone token was checked by the
 * caller against the phone in the fingerprint; an email proof must be the one already spent on this booking, or a fresh
 * valid one for the same address (spent here). An idempotency key alone opens nothing.
 */
async function replay(
  deps: Deps,
  tx: Transaction,
  idem: IdempotencyDoc,
  request: CreateBookingRequest,
  now: number,
  manageToken: string,
  professionalName: string
): Promise<TxResult> {
  const r = refs(deps.db);
  const ref = r.booking(idem.bookingId);
  const booking = dataOf<BookingDoc>(await tx.get(ref));
  if (!booking || !ACTIVE_BOOKING_STATUSES.includes(booking.status)) throw new AppError('BOOKING_NOT_ACTIVE');
  const proof = request.proof;
  const email = request.client.email ?? '';
  // An unverified request can only replay an unverified request: the same key never upgrades or downgrades a proof.
  if ((proof.kind === 'whatsapp') !== (booking.verification === 'whatsapp')) throw new AppError('VERIFICATION_FAILED');
  const releaseProof =
    proof.kind === 'email' && proofHash(proof.proof) !== idem.proofHash
      ? await useEmailProof(tx, deps.db, deps.pepper, proof.proof, email, { slug: request.slug, purpose: 'booking' }, now)
      : proof.kind === 'device'
        ? await useTrustedDevice(tx, deps.db, deps.pepper, proof.token, request.slug, email, now)
        : undefined;
  const hashes = withNewTokenHash(booking.manageTokenHashes, tokenHash(manageToken));
  tx.update(ref, { manageTokenHashes: hashes, updatedAt: FieldValue.serverTimestamp() });
  releaseProof?.();
  return { kind: 'created', booking: { ...booking, manageTokenHashes: hashes }, bookingId: ref.id, professionalName, replay: true };
}

/**
 * Caps the unverified requests one contact may leave waiting with one professional (verify-fallback item 1): two at a
 * time per phone and per address. Read inside the booking transaction, so two calls at once cannot both pass the cap.
 */
async function refusePendingUnverified(
  reader: ReturnType<typeof txReader>,
  deps: Deps,
  ownerUid: string,
  who: { phoneHash: string; emailHash: string | undefined; ipHash: string },
  now: number
): Promise<void> {
  const r = refs(deps.db);
  const byPhone = await reader.query(r.bookings().where('ownerUid', '==', ownerUid).where('phoneHash', '==', who.phoneHash));
  const byEmail = who.emailHash
    ? await reader.query(r.bookings().where('ownerUid', '==', ownerUid).where('emailHash', '==', who.emailHash))
    : undefined;
  const byIp = await reader.query(r.bookings().where('ownerUid', '==', ownerUid).where('requestIpHash', '==', who.ipHash));
  const waiting = (docs: readonly { data(): unknown }[]): BookingDoc[] =>
    docs
      .map((doc) => doc.data() as BookingDoc)
      .filter(
        (booking) =>
          booking.status === 'pendingApproval' &&
          booking.verification === 'whatsapp' &&
          (msOpt(booking.pendingExpiresAt) ?? 0) > now
      );
  const limits: [BookingDoc[], number][] = [
    [waiting(byPhone.docs), MAX_PENDING_UNVERIFIED_PER_CONTACT],
    [waiting(byEmail?.docs ?? []), MAX_PENDING_UNVERIFIED_PER_CONTACT],
    // SEC-06: from one address (an IPv6 /64) only one unverified request waits at a time, so a few machines cannot
    // fill her day with requests nobody proved.
    [waiting(byIp.docs), MAX_PENDING_UNVERIFIED_PER_IP]
  ];
  for (const [found, max] of limits) {
    if (found.length >= max) {
      const soonest = Math.min(...found.map((booking) => msOpt(booking.pendingExpiresAt) ?? now));
      throw new AppError('RATE_LIMITED', { retryAfterSeconds: Math.max(1, Math.ceil((soonest - now) / 1000)) });
    }
  }
}
