// Every cap and rate limit of the server in one file, so they can be reviewed together (docs/11 section 6).
// A limit is `{ limit, windowSeconds }`: at most `limit` calls in a fixed window.

export interface RateLimit {
  readonly limit: number;
  readonly windowSeconds: number;
}

const perMinute = (limit: number): RateLimit => ({ limit, windowSeconds: 60 });
const perHour = (limit: number): RateLimit => ({ limit, windowSeconds: 3600 });
const perDay = (limit: number): RateLimit => ({ limit, windowSeconds: 86_400 });

export const RATE = {
  publicPageIp: perMinute(120),
  slotsIp: perMinute(60),
  holdIp: perHour(20),
  emailCodeEmail: perHour(5),
  /** SEC-27 (D268): one carrier NAT address can stand for many real clients in Brazil; the address's own limit stays tight. */
  emailCodeIp: perHour(20),
  /** SEC-01: under the project's daily e-mail budget (D77), so one page cannot spend every professional's codes. */
  emailCodeOwnerDay: perDay(40),
  emailCodeVerifyEmail: perHour(10),
  /** SEC-10: wrong codes one address may type for one page and purpose in a day, across new codes; then it is locked. */
  emailCodeFailDay: perDay(10),
  createBookingIp: perHour(10),
  createBookingPhone: perHour(5),
  createBookingOwnerDay: perDay(300),
  /**
 * "I didn't get the code": unverified requests confirmed on WhatsApp (no proof, so tighter than createBooking). SEC-27
 * (D268): kept at 5 a day per caller address even behind carrier NAT: nobody proved anything, and a client it refuses
 * still has the e-mail code or her WhatsApp.
 */
  unverifiedIp: perDay(5),
  unverifiedEmail: perDay(3),
  unverifiedPhone: perDay(3),
  /** SEC-06: each one holds her time and sends a push, so about ten a day (was 50). */
  unverifiedOwnerDay: perDay(10),
  /** "Forget this device". */
  forgetDeviceIp: perHour(20),
  /** JOURNEY-08: the per-client pause check a returning browser makes before the e-mail code. */
  bookingGateIp: perHour(60),
  /** Emails about bookings (confirmation, approval, change) per professional, to protect cost and sender reputation. */
  bookingEmailOwnerDay: perDay(30),
  /** SEC-01: e-mails of any kind one address receives in a day, so nobody can aim the sender at one inbox. */
  emailRecipientDay: perDay(12),
  findBookingsIp: perHour(10),
  findBookingsPhone: perHour(5),
  waitlistIp: perHour(5),
  waitlistPhoneDay: perDay(3),
  /** SEC-11: new waiting-list entries one professional receives a day; nobody proves who joins, so a script cannot fill her list. */
  waitlistOwnerDay: perDay(20),
  tokenCallsToken: perMinute(60),
  tokenCallsIp: perMinute(120),
  tokenActionsToken: perHour(20),
  sealedBooking: perHour(5),
  sealedIp: perHour(20),
  slugCheckOwner: perMinute(30),
  publishOwner: perMinute(30),
  /** D280: "See the whole page" asks for a fresh preview each time it opens. */
  previewOwner: perHour(60),
  mailboxOwner: perMinute(120),
  ownerCalls: perMinute(120),
  /** "Message <client>" asks for the client's own manage link (`mintManageLink`). */
  manageLinkOwner: perHour(60),
  /** FORMS-B: her app makes (or asks again for) a form link per client; "share again" calls it once more. */
  formLinkOwner: perHour(120),
  /**
   * FORMS-B: one answer per form link. SEC-09 (D188): a link may also carry up to 20 photos and files (form import
   * fidelity, 2026-12), each in its own envelope and retried on its own, so 50 covers a full form with retries; the
   * link's slots cap what is kept.
   */
  sealedFormLink: perHour(50),
  /** D229: her consent pages go up once per page whatever the number of links; a few documents an hour, with retries. */
  consentPagesOwner: perHour(60),
  deleteOwnerDay: perDay(20),
  /**
   * SEC-08: `deleteClientServerData` reads and deletes up to 200 bookings with their items per call, so it has its own
   * limit instead of the general 120 a minute: about 30 clients an hour (one client can take two calls, its bookings and
   * its form links). The app's outbound queue retries a refused call later, so a long clean-up only takes longer.
   */
  deleteClientOwner: perHour(60),
  /** D346: a new device asks for her key; a few tries an hour (a number that expired, a retry), and a day's cap. */
  keyRequestOwner: perHour(5),
  keyRequestOwnerDay: perDay(10),
  keyRequestIp: perHour(10)
} as const;

/** Seconds between two verification emails to the same address. */
export const EMAIL_RESEND_SECONDS = 30;
/** A code lasts 30 minutes: an e-mail can be slow, and a late code is still the same person's code (5 tries). */
export const EMAIL_CODE_TTL_SECONDS = 1800;
/** The soft hold under a booking code is stretched to this, not to the code's life: a slot is not kept for 30 minutes. */
export const EMAIL_CODE_HOLD_SECONDS = 600;
export const EMAIL_CODE_MAX_ATTEMPTS = 5;
export const EMAIL_PROOF_TTL_SECONDS = 1800;
/** D345: devices kept per account; an 11th replaces the one seen longest ago. */
export const MAX_DEVICES_PER_ACCOUNT = 10;
/** D345: how long a removed device's id is remembered, so that install cannot come back on its own. */
export const REMOVED_DEVICE_DAYS = 365;
/** D343: a key request (and its number) lasts 10 minutes. */
export const KEY_REQUEST_MINUTES = 10;
/** D346: open key requests per account at once; a device has one (a new one replaces it). */
export const MAX_OPEN_KEY_REQUESTS = 3;
/** SEC-07 (D347): changing a key (inbox key, seed fingerprint) needs a sign-in at most this old. */
export const RECENT_SIGN_IN_SECONDS = 300;
/** A phone sign-in older than this is not accepted as proof (docs/10 section 3). */
export const PHONE_AUTH_MAX_AGE_SECONDS = 600;

export const MAX_MANAGE_TOKENS_PER_BOOKING = 5;
/** `mintManageLink` returns the same link for this long, so opening the message sheet twice does not use up a token. */
/**
 * WORK-06: how long after her cancellation of a link visit the server still restores it. The app offers the undo for
 * 15 minutes (`AppointmentTransitions.undoWindow`); the server allows longer so an undo queued offline still lands.
 */
export const OWNER_RESTORE_MINUTES = 60;

export const MANAGE_LINK_REUSE_MINUTES = 30;
/**
 * An unverified (WhatsApp) request waits at most this long for her answer, then the time is released. SEC-06: 4 hours
 * (was 24), so requests nobody proved cannot keep a day of her calendar; a real client who wrote to her is answered
 * well within it, and she can still book the time by hand.
 */
export const UNVERIFIED_REQUEST_HOURS = 4;
/** CROSS-SYSTEM-12: a verified request she never answers is released after this long (or at the visit's start). */
export const VERIFIED_REQUEST_HOURS = 48;
/** WEB-05: how long a purged booking's personal link still leads the client to her booking page (LapsedLinkDoc). */
export const LAPSED_LINK_DAYS = 180;
/**
 * D62-10: how long an address she left keeps leading to her new one (and stays reserved for her). The app promises it
 * in the address-change warning: contracts/limits.json carries the same number for both sides (sharedLimits.test.ts).
 */
export const MOVED_SLUG_DAYS = 365;
/** JOURNEY-07 (SV-03): a paused client's try to book stays for her this long after the last one (BookingAttemptDoc). */
export const BOOKING_ATTEMPT_DAYS = 30;
/** At most one push per paused client per this many hours, however often she tries. */
export const BOOKING_ATTEMPT_PUSH_HOURS = 24;
/** Unverified requests one phone or one e-mail may have waiting with one professional at the same time. */
export const MAX_PENDING_UNVERIFIED_PER_CONTACT = 2;
/** SEC-06: unverified requests one caller's address (an IPv6 /64) may have waiting with one professional. */
export const MAX_PENDING_UNVERIFIED_PER_IP = 1;
/** SEC-06: live soft holds one caller's address may keep on one professional's calendar at the same time. */
export const MAX_LIVE_HOLDS_PER_IP = 3;
/** A trusted-device token (returning clients skip the code) lives this long and is never renewed. */
export const TRUSTED_DEVICE_DAYS = 90;
/** Trusted devices kept per e-mail and page; a new one replaces the oldest. */
export const MAX_TRUSTED_DEVICES = 5;
/** Sealed items one booking may leave in the mailbox before the app acknowledges them (a cap on what one link can cost). */
export const MAX_SEALED_PER_BOOKING = 20;
/**
 * D177: sealed photos of herself (kind `avatar`) one booking may ever send. Two leaves room for "send another" after
 * a first try, and no more: a photo is only a face for her calendar.
 */
export const MAX_AVATARS_PER_BOOKING = 2;
export const MAX_RANGE_DAYS = 42;
export const MAX_ALTERNATIVES = 5;
export const ALTERNATIVES_SEARCH_DAYS = 14;
export const MAX_WAITING_PER_OWNER = 100;
export const OFFER_DEFAULT_MINUTES = 180;

export const SIZE = {
  intakeBytes: 256 * 1024,
  /**
   * FORMS-B: the sealed answers to one of her own forms, no photos. Form import fidelity (2026-12): up to 150 questions
   * with long answers and a signature drawing or two (`FORM.signatureBytes`), so 192 KiB: still under `inlineBytes`.
   */
  formBytes: 192 * 1024,
  checkinBytes: 3 * 1024 * 1024,
  dataRequestBytes: 8 * 1024,
  /**
   * D177: the client's photo of herself, a 400 px JPEG of at most 120 KB as base64, padded to 16 KiB blocks. With the
   * slack it stays under `inlineBytes`, so an avatar always stays in Firestore (never in Storage).
   */
  avatarBytes: 192 * 1024,
  /**
   * D188 (C4): one photo a client sends for a photo request, sealed on its own: a JPEG of at most 2048 px and 3 MiB
   * (the page shrinks it; `REQUEST.photoBytes`) as base64, in 16 KiB blocks. Above `inlineBytes`, so it goes to Storage.
   */
  formPhotoBytes: 4 * 1024 * 1024 + 64 * 1024,
  /** D188 (C4): one file (a PDF or a photo) of at most 10 MiB (`REQUEST.fileBytes`) as base64, in 16 KiB blocks. */
  formFileBytes: 14 * 1024 * 1024,
  /**
   * D191: a consent signature: name, guardian, the drawing (a PNG of at most 64 KiB) and a selfie (a JPEG of at most
   * 400 KiB), as base64, in 16 KiB blocks. Usually above `inlineBytes` with a selfie, so it goes to Storage.
   */
  consentSignatureBytes: 640 * 1024,
  /**
   * D236: the client's address for a home visit (street, complement, neighbourhood, city, postal code, a note: a few
   * hundred characters), padded to 1 KiB blocks like the health form.
   */
  addressBytes: 4 * 1024,
  /** Envelope overhead allowed on top of the plaintext cap: padding, the 16 byte tag. */
  envelopeSlackBytes: 1024,
  /** Above this an envelope goes to Cloud Storage instead of Firestore (docs/11 section 2). */
  inlineBytes: 200 * 1024,
  profileBytes: 700 * 1024,
  photoBytes: 120 * 1024,
  intakeTemplateBytes: 200 * 1024,
  portalBytes: 64 * 1024
} as const;

/** FORMS-B (D132): a form link stops taking answers this long after it was made (the mailbox's own life). */
export const FORM_LINK_DAYS = 30;
/** FORMS-B: an expired form link is kept this long, so the page can say "expired" instead of "not found", then purged. */
export const FORM_LINK_PURGE_DAYS = 7;

/**
 * FORMS-B: the caps of a published form (forms-link-contract.md section 4). The app's `CustomFormRules` keeps her inside
 * them; the server refuses anything bigger, so one link document can never approach Firestore's 1 MiB.
 *
 * Form import fidelity (docs/plans/form-import-fidelity-2026-12.md, C9): a real anamnesis must fit (the owner's is 114
 * questions in 9 sections, several over 300 characters), so 150 questions (sections not counted), 500 characters each,
 * 30 options of 200, and the whole published form at most `wireBytes` as JSON: a link document stays well under 1 MiB
 * whatever the alphabet (`formLinkSize.test.ts`).
 */
export const FORM = {
  titleChars: 120,
  detailsChars: 1000,
  questions: 150,
  questionChars: 500,
  options: 30,
  optionChars: 200,
  /** Section headings (kind `section`), on top of the questions. */
  sections: 60,
  /** The words a client signs in a signature step (kind `signature`), verbatim from her document. */
  signatureTextChars: 4000,
  signatures: 2,
  /** The published form as UTF-8 JSON. */
  wireBytes: 512 * 1024
} as const;

/**
 * D188: photo and file requests (forms-link-contract.md section 4). The app's `FormRequestRules` and the page hold the
 * same numbers. A link accepts at most as many photo and file envelopes as its form asks for (SEC-09).
 */
export const REQUEST = {
  /** Form import fidelity (C4): "front, left side, right side" plus optional regions; was 4. */
  photoCount: 6,
  /** What each photo of a request shows ("Front", "Left side"), at most one per photo. */
  photoLabelChars: 60,
  /** How to take the photos, under the request's title on the page (D199): the length of a question. */
  photoDetailsChars: 240,
  fileCount: 3,
  /** Was 10: an anamnesis asks for current photos, optional regions and photos from before (C4). */
  itemsPerForm: 20,
  /** What the page makes of a photo: at most 2048 px, a JPEG well under this. */
  photoBytes: 3 * 1024 * 1024,
  fileBytes: 10 * 1024 * 1024
} as const;

/** D188 (G): a consent by link. Her words, copied as they are, up to about ten printed pages (`FormConsentText`). */
export const CONSENT = {
  textChars: 20_000,
  /** D191: what the page sends at most, decoded: the drawn signature and the selfie. */
  signatureBytes: 64 * 1024,
  selfieBytes: 400 * 1024,
  nameChars: 120,
  /**
   * D227: her own document, shown to the client as its pages (pictures, so no browser needs a PDF viewer): at most
   * this many pages, each a JPEG of at most `pageBytes` and `pageSide` pixels on its long side (the app's
   * `ConsentPageRules`).
   */
  documentPages: 10,
  pageBytes: 600 * 1024,
  pageSide: 1600,
  /** D229: the pages one `putConsentPages` call carries, so a request stays small on a phone's connection. */
  pagesPerCall: 4,
  /** D227: the document's file name, as she chose it. */
  fileNameChars: 120,
  /** D227: the image-use words she writes for the separate tick (D55: never Bello Hub's). */
  imageUseChars: 500
} as const;

/** SEC-09: one mailbox alert per professional in this window; the items after it only wake the app. */
export const MAILBOX_RING_MINUTES = 10;
/** SEC-11: one waiting-list alert per professional in this window; the entries after it only wake the app. */
export const WAITLIST_RING_MINUTES = 60;

/** Rows handled per cleanup pass; the job loops until a pass finds nothing. */
export const CLEANUP_BATCH = 200;
