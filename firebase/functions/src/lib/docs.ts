// The shape of every stored document and the collection names (docs/05 layer B, docs/11 section 2).
// Dates are Firestore Timestamps (UTC). All of this is operational data: nothing here can hold a health answer.

import type { Timestamp } from 'firebase-admin/firestore';

import type { LocaleId } from '../contracts/common.js';
import type { PublicConsentWire, PublicFormWire } from '../contracts/forms.js';
import type { VisitMode } from '../contracts/profile.js';
import type { NotificationPrefsDoc } from './notificationPrefs.js';
import type { OptionSnapshot, PublishedOption } from './serviceOptions.js';
import type { CancellationPolicy, NoShowAction, NoShowMark, NoShowPolicy, PendingReason, PlanState } from './rules.js';

export const C = {
  accounts: 'accounts',
  registrations: 'registrations',
  slugs: 'slugs',
  publicProfiles: 'publicProfiles',
  intakeForms: 'intakeForms',
  businessLocations: 'businessLocations',
  availability: 'availability',
  bookings: 'bookings',
  holds: 'holds',
  inbox: 'inbox',
  items: 'items',
  portal: 'portal',
  rescheduleRequests: 'rescheduleRequests',
  waitlist: 'waitlist',
  contacts: 'contacts',
  devices: 'devices',
  tokens: 'tokens',
  calendarLocks: 'calendarLocks',
  emailCodes: 'emailCodes',
  emailProofs: 'emailProofs',
  trustedDevices: 'trustedDevices',
  idempotency: 'idempotency',
  rate: 'rate',
  audit: 'audit',
  /** WEB-05: a personal link whose booking was purged, kept only to lead the client back to her booking page. */
  lapsedLinks: 'lapsedLinks',
  /** JOURNEY-07 (SV-03): a client she paused tried to book; one document per client and professional. */
  bookingAttempts: 'bookingAttempts',
  /** FORMS-B (D132): one individual form link per client and form version; nothing about the client. */
  formLinks: 'formLinks',
  /** D280: her page preview, one per professional (document id = her uid); a token hash, her draft page, 30 minutes. */
  pagePreviews: 'pagePreviews',
  /** D345: a device she removed, under `devices/{uid}`, so that install's next registration is refused. */
  removed: 'removed',
  /** D346: a new device asking for her vault key; 10 minutes. */
  keyRequests: 'keyRequests',
  /** Emulator only: what the fake push sender and fake mailer saw, so end-to-end tests can wait on it. */
  emulatorOutbox: 'emulatorOutbox'
} as const;

export interface InboxKeyringEntry {
  keyId: string;
  pub: string;
  createdAt: Timestamp;
  retiredAt?: Timestamp;
  /** D51: the rotation that retired this key reported it as exposed; it stopped accepting envelopes at `retiredAt`. */
  compromisedAt?: Timestamp;
}

export interface AccountDoc {
  schemaVersion: 1;
  phone?: string;
  slug?: string;
  countryCode: string;
  locale: LocaleId;
  dataRegion: 'eu';
  /** Written by functions only (App Store verification). The client reads it. */
  plan: { state: PlanState; expiresAt?: Timestamp; source?: 'appStore' };
  /** Written by functions only. Never decremented. */
  registrations: { count: number; freeLimit: number };
  /**
   * D61: new phones booking online wait for her approval (`freeRegistrationsUsed`). Written by her iPhone through
   * `setHoldNewClients` on purpose: since D59 the plan is decided on the iPhone, so this is NOT a server-owned sensitive
   * field like `plan` (a modified app could leave it off, as it could skip the in-app gate). Absent means off.
   */
  holdNewClients?: boolean;
  holdNewClientsAt?: Timestamp;
  /** SET-02: her notification choices for the pushes (`setNotificationPrefs`). Absent: every alert, no quiet hours. */
  notificationPrefs?: NotificationPrefsDoc;
  inboxKeyring: InboxKeyringEntry[];
  /** When the cleanup job should drop retired keys that no envelope can reference any more (absent: nothing to drop). */
  inboxKeyringPruneAt?: Timestamp;
  /** D346 (plan option A): SHA-256 of her vault seed as the app computes it, never the key. Set by `setSeedFingerprint` only. */
  seedFingerprint?: string;
  seedFingerprintAt?: Timestamp;
  deletion: { requestedAt?: Timestamp };
  appAccountToken: string;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}

/** One per client id (or per booking-registered phone), never deleted by a client delete. `alias` entries only make a
 * client id idempotent after her phone was already counted; they do not count themselves. */
export interface RegistrationDoc {
  registeredAt: Timestamp;
  source: 'app' | 'booking' | 'alias';
}

/**
 * WEB-05: `lapsedLinks/{tokenHash}`, written when a booking leaves the server (D30, `purgeAt`) for each of its manage
 * token hashes. It holds the professional's public address and nothing about the client, so an old personal link (a
 * confirmation e-mail opened months later) can still offer "Book with {name}" instead of a dead end. Gone after
 * `LAPSED_LINK_DAYS`, and with her account.
 */
export interface LapsedLinkDoc {
  slug: string;
  ownerUid: string;
  expiresAt: Timestamp;
}

export interface SlugDoc {
  ownerUid: string;
  claimedAt: Timestamp;
  /**
   * D62-10: an address she left for `movedTo`. It stays hers (nobody else can claim it) and the page follows it to the
   * new one until `expiresAt` (`MOVED_SLUG_DAYS`), when the cleanup job releases it.
   */
  movedTo?: string;
  movedAt?: Timestamp;
  expiresAt?: Timestamp;
}

/**
 * D56: the shape of a visit, all optional (absent is 0). On a service it is what she set; on a booking, a hold or a
 * busy appointment it is a snapshot taken when it was made, so a later edit of the service never moves a booked visit.
 */
export interface TimingFields {
  prepMinutes?: number;
  cleanupMinutes?: number;
  processingStartMinutes?: number;
  processingMinutes?: number;
}

export interface ProfileService extends TimingFields {
  id: string;
  name: string;
  category?: string;
  durationMinutes: number;
  price?: { display: 'show' | 'startingFrom' | 'onRequest'; amount?: number };
  /** D183: the options, in her order; a booking names one (`one`, the default) or several (`oneOrMore`). */
  options?: PublishedOption[];
  optionChoice?: 'one' | 'oneOrMore';
  /** D184: absent is a plain service. */
  kind?: 'service' | 'package';
  package?: PackageTerms;
}

/** D184: a package's sessions of one service, one every `intervalWeeks`. Information only. */
export interface PackageTerms {
  serviceId: string;
  sessions: number;
  intervalWeeks: number;
}

export interface ProfileAddOn {
  id: string;
  name: string;
  minutes: number;
  priceText?: string;
  /** D190: offered only with these services or categories; both absent or empty means every service. */
  showsWithServiceIDs?: string[];
  showsWithCategories?: string[];
}

export interface PublicProfileDoc {
  schemaVersion: 1;
  slug: string;
  displayName: string;
  businessName?: string;
  bio?: string;
  city?: string;
  /** D116: absent reads as `studio`. */
  visitMode?: VisitMode;
  /** D116: only with `clientHomes` or `both`. */
  serviceArea?: string;
  regionCode: string;
  photo?: string;
  timeZoneID: string;
  currencyCode: string;
  locales: LocaleId[];
  whatsappE164?: string;
  credentials: { title: string; institution?: string; year?: number; registrationNumber?: string }[];
  services: ProfileService[];
  /** D182: the order of her categories; absent is first-seen order. */
  categoryOrder?: string[];
  addOns: ProfileAddOn[];
  booking: {
    acceptingBookings: boolean;
    pausedUntil?: Timestamp;
    requiresApproval: boolean;
    maxGuests: 0 | 1 | 2;
    maxDaysAhead: number;
  };
  policy: CancellationPolicy;
  rulesText: Partial<Record<LocaleId, string>>;
  legalNotice?: string;
  inboxKey: { keyId: string; alg: 'hpke-v1'; pub: string };
  /** Where she works, only when she chose to show it on the booking page (`visibility: public`). */
  location?: PublicLocation;
  updatedAt: Timestamp;
}

/** Her address as the app wrote it: the lines, an optional "how to find us" note and the two map links. */
export interface PublicLocation {
  lines: string[];
  directions?: string;
  maps: { apple: string; google: string };
}

/**
 * Function-only. Where she works and who may see it (owner, 2026-10-11). Kept out of the world-readable profile: with
 * `confirmed` only a client with a confirmed booking gets it (getBooking, e-mails, the calendar file). Removed when she
 * publishes without an address and when the account is deleted.
 */
export interface BusinessLocationDoc {
  ownerUid: string;
  location: PublicLocation;
  visibility: 'confirmed' | 'public';
  updatedAt: Timestamp;
}

/**
 * Function-only. The health-form template (the questions): not in the world-readable profile. Only the questions: the
 * booking page never asks for a signature (D235), and anything else an older document carries is never read or
 * returned; the next `publishProfile` replaces the whole document.
 */
export interface IntakeFormDoc {
  ownerUid: string;
  slug: string;
  formVersion: number;
  template: Record<string, unknown>;
  updatedAt: Timestamp;
}

export interface BusyEntry extends TimingFields {
  start: Timestamp;
  end: Timestamp;
  kind: 'appointment' | 'block';
  appointmentId?: string;
}

/** Function-only: the scheduling rules and the no-show policy. */
export interface AvailabilityDoc {
  ownerUid: string;
  timeZoneID: string;
  weekly: { weekday: number; startMinutes: number; endMinutes: number }[];
  breaks: { weekday?: number; startMinutes: number; endMinutes: number }[];
  daysOff: { startDate: string; endDate: string }[];
  bufferMinutes: number;
  minNoticeHours: number;
  maxDaysAhead: number;
  /** D56: the grid of start times; 0 is "match the service". Absent means 15. */
  slotStepMinutes?: number;
  /** D56: "Keep my day compact". Absent means on. */
  compactDay?: boolean;
  busy: BusyEntry[];
  noShow: NoShowPolicy;
  reminderHourLocal: number;
  updatedAt: Timestamp;
}

/**
 * D280: the page preview of `createPagePreview`, function-only (`pagePreviews/{uid}`). Her draft page and hours as
 * `publishProfile` and `publishAvailability` would store them, never published: no slug document, keyring or health
 * form changes. A new preview replaces the previous one (so its token stops working); gone after `expiresAt`.
 */
export interface PagePreviewDoc {
  ownerUid: string;
  /** SHA-256 of `pagePreview:<token>`; the token itself is never stored. */
  tokenHash: string;
  profile: PublicProfileDoc;
  availability?: AvailabilityDoc;
  /** Her draft has a health form (its questions are not kept: the preview never opens it). */
  intakeAvailable: boolean;
  createdAt: Timestamp;
  expiresAt: Timestamp;
}

export type BookingStatus = 'confirmed' | 'pendingApproval' | 'cancelledByClient' | 'cancelledByPro' | 'declined' | 'completed' | 'noShow';

/** Statuses that occupy time on the calendar. */
export const ACTIVE_BOOKING_STATUSES: readonly BookingStatus[] = ['confirmed', 'pendingApproval'];

export interface BookingDoc extends TimingFields {
  schemaVersion: 1;
  ownerUid: string;
  slug: string;
  status: BookingStatus;
  pendingReason?: PendingReason;
  serviceId: string;
  /** With options, the composed name ("Laser hair removal: Underarm + Upper lip", D183). */
  serviceName: string;
  durationMinutes: number;
  /** D183: the options booked, with their minutes and price as published then. Absent: a service without options. */
  serviceOptions?: OptionSnapshot[];
  /** D184: the first session of a package was booked; the app gives the client its treatment plan. */
  package?: PackageTerms;
  addOns: { id: string; name: string; minutes: number }[];
  guestCount: number;
  startsAt: Timestamp;
  endsAt: Timestamp;
  timeZoneID: string;
  client: { name: string; phone: string; email?: string; locale: LocaleId };
  phoneHash: string;
  emailHash?: string;
  note?: string;
  /** SHA-256 of each valid manage token (the token itself is never stored). At most five. */
  manageTokenHashes: string[];
  origin: 'bookingLink' | 'rebook' | 'waitlist' | 'manual';
  /** D47: the rules in force when the booking was made. Later edits by the professional never change them. */
  policy: CancellationPolicy;
  /** D47: the rule texts (per booking language) published at booking time. Absent on bookings made before the snapshot. */
  rulesText?: Partial<Record<LocaleId, string>>;
  /** D47: what the no-show policy meant for this client at booking time. Absent on bookings made before the snapshot. */
  noShowPolicy?: { isOn: boolean; limit: number; lateCancelCounts: boolean };
  clientConfirmedAt?: Timestamp;
  /** D62-8: who set `clientConfirmedAt`. Absent: the client herself on her page. */
  confirmedBy?: 'professional';
  lateByMinutes?: number;
  lateReportedAt?: Timestamp;
  rescheduleCount: number;
  cancelledAt?: Timestamp;
  cancelledBy?: 'client' | 'professional';
  isLateCancellation?: boolean;
  cancelReason?: string;
  /** JOURNEY-02: a `cancelledByClient` she recorded in the app for the client (`cancelBookingByOwner` `by: "client"`). */
  recordedByOwner?: boolean;
  intakeSubmittedAt?: Timestamp;
  /**
   * D177: how many sealed photos (kind `avatar`) this booking's link has sent. A count and nothing else: the server
   * cannot see the photo. At most MAX_AVATARS_PER_BOOKING; it does not go down when the app collects them.
   */
  avatarItems?: number;
  reminderSentAt?: Timestamp;
  /**
   * When the professional's app last asked for this booking's manage link (`mintManageLink`). The token itself is never
   * stored: it is derived from the pepper, the booking id and this instant, so a second call within the reuse window
   * returns the same link instead of using up one of the five.
   */
  ownerLinkMintedAt?: Timestamp;
  /**
   * `whatsapp`: the client could not receive the e-mail code and confirms with the professional on WhatsApp. The booking
   * is a request (`pendingApproval`) whose contact details are NOT verified; `reference` is the code she quotes in her
   * message and `pendingExpiresAt` is when the time is released if nobody answers. Absent: verified (code or device).
   */
  verification?: 'whatsapp';
  reference?: string;
  /**
   * D82: nothing proved the phone is the client's (no SMS code, and no e-mail already proven for that phone): the app
   * asks her before filing the visit under a client with that number. Absent: proven.
   */
  phoneUnproven?: true;
  /** SEC-06: an unverified request only, the keyed hash of the caller's address (/64 for IPv6); one waits per address. */
  requestIpHash?: string;
  pendingExpiresAt?: Timestamp;
  /** Set by the cleanup job when an unverified request was released unanswered (status becomes `declined`). */
  expiredAt?: Timestamp;
  /**
   * JOURNEY-07 (SV-03): the client had reached her no-show limit when this booking was made (her policy on, any action),
   * so the app can tell her. Written once at creation, never `false` (absent otherwise).
   */
  noShowLimitReached?: true;
  /**
   * D116: a home visit (she goes to the client). Set once at creation from the page's mode and the client's choice;
   * absent: at her place. No client address is ever sent or stored with it: she asks the client for it herself.
   */
  atClientHome?: true;
  /** The last thing the CLIENT did (set only by client-initiated updates). The booking trigger pushes on a change of it. */
  lastClientAction?: { kind: 'rescheduled' | 'confirmed' | 'late' | 'cancelled'; at: Timestamp };
  createdAt: Timestamp;
  updatedAt: Timestamp;
  /** endsAt + 7 days (D30). */
  purgeAt: Timestamp;
}

export interface HoldDoc extends TimingFields {
  ownerUid: string;
  /** SEC-06: a soft hold only, the keyed hash of the caller's address (/64 for IPv6), to cap live holds per address. */
  ipHash?: string;
  slug: string;
  serviceId: string;
  /** D183: the options held; absent for a service without options. */
  optionIds?: string[];
  addOnIds: string[];
  guests: number;
  startsAt: Timestamp;
  endsAt: Timestamp;
  expiresAt: Timestamp;
  holdKeyHash: string;
  kind: 'soft' | 'offer';
  waitlistId?: string;
  /** An offer made with "Suggest another time" on this (now declined) booking request. */
  suggestedForBookingId?: string;
}

/** `avatar` (D177): the client's own photo, sent after she booked; only wakes the app (D67). */
/**
 * D188: `formPhoto` and `formFile`, one photo or file sent for a request of her own form (one envelope each, large
 * ones in Storage; they only wake the app), and `consentSignature`, a consent signed by link (D191). D236: `address`,
 * the client's address for a home visit, through the booking's own link; it only wakes the app.
 */
export type MailboxKind = 'intake' | 'checkin' | 'datarequest' | 'form' | 'avatar' | 'formPhoto' | 'formFile' | 'consentSignature' | 'address';

export interface InboxItemDoc {
  ownerUid: string;
  /** The booking whose link sent it; absent for an item that came through a form link (`formLinkId`). */
  bookingId?: string;
  /** FORMS-B: the form link that sent it. */
  formLinkId?: string;
  kind: MailboxKind;
  keyId: string;
  sizeBytes: number;
  ctHash: string;
  createdAt: Timestamp;
  expiresAt: Timestamp;
  envelope?: { v: 1; suite: string; keyId: string; kind: string; itemId: string; enc: string; ct: string };
  storagePath?: string;
}

/**
 * FORMS-B (D132): `formLinks/{linkId}`, function-only. One individual link to one form version, made by her app (the
 * `linkId` is the app's; only the app knows which client it is for). It holds her uid, the hash of the derived token,
 * the published questions of a custom form (or "health") and dates: never anything about the client. The first sealed
 * answer sets `answeredAt` together with the item id and ciphertext hash it came with, so a retry of that same
 * envelope stays a success after the app collected it. Deleted when she cancels it, with her account, and at `purgeAt`.
 */
export interface FormLinkDoc {
  ownerUid: string;
  tokenHash: string;
  /** D188: `consent`, one of her consents to sign by link. */
  kind: 'custom' | 'health' | 'consent';
  /** Only for `custom`: the version as the client's page shows it (`PublicFormWire`). */
  form?: PublicFormWire;
  /** Only for `consent`: her words, their version and hash, the selfie choice (`PublicConsentWire`). */
  consent?: PublicConsentWire;
  /** `custom`: `form.version`; `consent`: `consent.version`; `health`: her intake form version when the link was made. */
  formVersion: number;
  /**
   * D188 (D, H2.2): the visit the link was sent for, so the page can say which appointment it is about. Only a time and
   * her time zone: never the client, the service or anything else of the booking.
   */
  visit?: { startsAt: Timestamp; timeZone: string };
  /** Only for `health` (W9, D253 option 3): the client gave a health form before, so the page asks what changed. */
  update?: true;
  /** SEC-09 (D188): the photo and file envelopes this link accepts, from its form's requests. Absent when none. */
  photoSlots?: number;
  fileSlots?: number;
  /**
   * The photo and file envelopes taken so far, by item id, with their ciphertext hash: the same envelope again is a
   * success (also after the app collected it), a new one past the slots is refused. At most `photoSlots + fileSlots`.
   */
  items?: Record<string, { kind: 'formPhoto' | 'formFile'; ctHash: string }>;
  createdAt: Timestamp;
  /** `createdAt` + `FORM_LINK_DAYS`. */
  expiresAt: Timestamp;
  /** `expiresAt` + `FORM_LINK_PURGE_DAYS`; the cleanup job and a TTL policy remove it then. */
  purgeAt: Timestamp;
  /**
   * W8c (defect #33): she cancelled the link. What is left is only what the page needs to say so (owner, token hash,
   * times): the form, the consent, the visit, the items and the opening go at once. Removed at `purgeAt` like any link.
   */
  cancelledAt?: Timestamp;
  answeredAt?: Timestamp;
  answeredItemId?: string;
  answeredCtHash?: string;
  /**
   * P6 (D230): when the client first opened the link (`getFormLinkContext`), so her app can say "opened" and hold the
   * reminder. A time only: never who, from where or how far she got. Absent on links nobody opened, and on links made
   * before P6.
   */
  openedAt?: Timestamp;
}

export interface PortalDoc {
  ownerUid: string;
  slug: string;
  clientRef: string;
  content: Record<string, unknown>;
  createdAt: Timestamp;
  updatedAt: Timestamp;
  lastAccessAt?: Timestamp;
  expiresAt: Timestamp;
  revokedAt?: Timestamp;
}

export interface RescheduleRequestDoc {
  ownerUid: string;
  bookingId: string;
  clientName: string;
  serviceName: string;
  currentStart: Timestamp;
  currentEnd: Timestamp;
  requestedStart: Timestamp;
  requestedEnd: Timestamp;
  note?: string;
  status: 'pending' | 'accepted' | 'declined' | 'cancelled';
  createdAt: Timestamp;
  respondedAt?: Timestamp;
  purgeAt: Timestamp;
}

export interface WaitlistDoc {
  ownerUid: string;
  slug: string;
  name: string;
  phone: string;
  phoneHash: string;
  locale: LocaleId;
  serviceId?: string;
  serviceName?: string;
  dayFrom: string;
  dayTo: string;
  status: 'waiting' | 'offered' | 'booked';
  createdAt: Timestamp;
  offeredAt?: Timestamp;
  expiresAt: Timestamp;
}

/**
 * JOURNEY-07 (SV-03): a client she paused (her no-show limit with "Pause online booking", or "Stop online booking" on
 * the client) tried to book with a proof (e-mail code, trusted device, personal link). One per client and professional
 * (`bookingAttemptId`), so a second try updates it. The app reads it (owner-read rule) to offer Message and Start the
 * count again; the server removes it when she does, when she deletes the client or the account, and after
 * `BOOKING_ATTEMPT_DAYS` without a new try.
 */
export interface BookingAttemptDoc {
  ownerUid: string;
  /** As the client typed it on the page: the app matches it to her client by the phone. */
  client: { name: string; phone: string };
  phoneHash: string;
  cause: 'noShows' | 'stopped';
  serviceName: string;
  /** The time the client wanted. */
  startsAt: Timestamp;
  attempts: number;
  firstAt: Timestamp;
  lastAt: Timestamp;
  /** When the last push for it went out (at most one a day). */
  notifiedAt?: Timestamp;
  /** `lastAt` + `BOOKING_ATTEMPT_DAYS`; the cleanup job and a TTL policy remove it then. */
  expiresAt: Timestamp;
}

export interface ContactDoc {
  ownerUid: string;
  phoneHash: string;
  /** This phone is one of her clients for the free-registration count (D42). */
  registered: boolean;
  registrationId?: string;
  bookingCount: number;
  /**
   * D82: keyed hashes of the addresses proven for this client (an e-mail code or trusted device on a booking that made
   * her the client, a booking with an SMS code, or a request she approved). Only these let the page treat a visitor
   * who typed this phone as this client.
   */
  emailHashes?: string[];
  lastIntakeAt?: Timestamp;
  marks: { id: string; at: Timestamp; kind: NoShowMark['kind'] }[];
  noShowResetAt?: Timestamp;
  onlineBookingStopped: boolean;
  createdAt: Timestamp;
  updatedAt: Timestamp;
}

/**
 * One app install (D345): `devices/{uid}/tokens/{deviceId}`. The document id is the app's own `deviceId` (a UUID), or
 * a hash of the token from an app that sends none yet.
 */
export interface DeviceDoc {
  fcmToken: string;
  platform: 'ios';
  locale?: LocaleId;
  /** The document id again, so a collection-group query finds the same install under another account. */
  deviceId: string;
  /** An Apple model identifier (`iPhone16,1`); absent from an app that sends none. */
  model?: string;
  firstSeenAt: Timestamp;
  /** Refreshed by every `registerDevice` (the app calls it at launch and at most daily on foreground). */
  lastSeenAt: Timestamp;
}

/** D345: `devices/{uid}/removed/{deviceId}`, a device she removed; that install's next registration is refused. */
export interface RemovedDeviceDoc {
  removedAt: Timestamp;
  /** 365 days; then the note goes (cleanup job and TTL). */
  expiresAt: Timestamp;
}

/** D346: `keyRequests/{requestId}`, a new device asking one of her devices for the vault key. Function-only. */
export interface KeyRequestDoc {
  ownerUid: string;
  /** The asking device. */
  deviceId: string;
  model: string;
  signedInWith: 'apple.com' | 'phone' | 'other';
  /** D348: SHA-256 over its temporary key and random value, sent first; the key itself comes later (`publicKey`). */
  commitment: string;
  /** D348: the device of hers that joined and its random value; only that device can approve. */
  approverDeviceId?: string;
  approverNonce?: string;
  joinedAt?: Timestamp;
  /** D348: its temporary X25519 public key and random value, base64url, byte for byte, revealed after the join. */
  publicKey?: string;
  nonce?: string;
  revealedAt?: Timestamp;
  status: 'pending' | 'approved' | 'refused';
  createdAt: Timestamp;
  expiresAt: Timestamp;
  answeredBy?: string;
  answeredAt?: Timestamp;
  /** The seed sealed to `publicKey`: the server cannot open it. Only on an approved request. */
  envelope?: { v: 1; suite: string; enc: string; ct: string };
}

export interface EmailCodeDoc {
  codeHash: string;
  purpose: 'booking' | 'find';
  attempts: number;
  sentAt: Timestamp;
  expiresAt: Timestamp;
}

export interface EmailProofDoc {
  emailHash: string;
  /** SEC-27: the page and the purpose the code was sent for; the proof works for those only. */
  slug: string;
  purpose: 'booking' | 'find';
  expiresAt: Timestamp;
  usedAt?: Timestamp;
}

/**
 * A trusted-device token (returning clients skip the code): the document id is the SHA-256 of the token, which only the
 * client's browser holds. Scoped to one page (`slug`) and one e-mail; never renewed. `phoneHash` lets a client delete
 * remove it with the rest of her data.
 */
export interface TrustedDeviceDoc {
  ownerUid: string;
  slug: string;
  emailHash: string;
  phoneHash: string;
  createdAt: Timestamp;
  expiresAt: Timestamp;
  lastUsedAt?: Timestamp;
}

export interface IdempotencyDoc {
  bookingId: string;
  ownerUid: string;
  fingerprint: string;
  /** Hash of the email proof the booking was made with: a replay must show the same proof (or a fresh one). */
  proofHash?: string;
  expiresAt: Timestamp;
}

export interface RateDoc {
  count: number;
  expiresAt: Timestamp;
}

export interface AuditDoc {
  /** SEC-19: `manageLinkMinted` and `manualBookingRegistered` record that she handed out a client link (no booking, no client). */
  kind: 'inboxKeyChanged' | 'seedFingerprintChanged' | 'deviceRemoved' | 'keyRequestApproved' | 'keyRequestRefused' | 'accountDeleted' | 'portalRevoked' | 'clientDataDeleted' | 'slugChanged' | 'manageLinkMinted' | 'manualBookingRegistered';
  actor: string;
  at: Timestamp;
  expiresAt: Timestamp;
  keyId?: string;
}

export type { NoShowAction };
