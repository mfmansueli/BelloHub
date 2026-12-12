// Owner functions (API.md section 6): the professional's iPhone app, authenticated and App Check protected.

import { z } from 'zod';

import {
  DocId,
  E164,
  Email,
  EnvelopeSchema,
  GuestsSchema,
  MAILBOX_KINDS,
  InboxKeySchema,
  Instant,
  LocalDateSchema,
  LocaleSchema,
  OkSchema,
  PlanSchema,
  SlugSchema,
  TimeZoneId,
  Token,
  Uuid,
  looseText,
  text,
  CountryCode
} from './common.js';
import { CONSENT } from '../config/limits.js';
import { DeviceModel } from './devices.js';
import { PublicConsentSchema, PublicFormSchema, Sha256Hex } from './forms.js';
import { AvailabilityInputSchema, PublicProfileInputSchema } from './profile.js';

const Decision = z.enum(['allowed', 'needsSubscription']);

// MARK: - Account and registrations (D42)

export const ensureAccount = {
  input: z.strictObject({ countryCode: CountryCode, locale: LocaleSchema }),
  output: z.strictObject({
    uid: z.string(),
    appAccountToken: Uuid,
    dataRegion: z.literal('eu'),
    registrations: z.strictObject({ count: z.number().int(), freeLimit: z.number().int() }),
    plan: PlanSchema,
    slug: SlugSchema.optional()
  })
};

export const reserveRegistration = {
  input: z.strictObject({ clientId: Uuid, phone: E164.optional() }),
  output: z.strictObject({
    decision: Decision,
    count: z.number().int(),
    freeLimit: z.number().int(),
    alreadyCounted: z.boolean()
  })
};

export const reserveRegistrations = {
  input: z.strictObject({
    clients: z.array(z.strictObject({ clientId: Uuid, phone: E164.optional() })).min(1).max(200)
  }),
  output: z.strictObject({
    results: z.array(z.strictObject({ clientId: Uuid, decision: Decision, alreadyCounted: z.boolean() })),
    count: z.number().int(),
    freeLimit: z.number().int()
  })
};

export const syncPlan = {
  input: z.strictObject({ signedTransaction: z.string().min(20).max(20_000) }),
  output: z.strictObject({ plan: PlanSchema })
};

// MARK: - Slug, profile, availability

export const isSlugAvailable = {
  input: z.strictObject({ slug: z.string().max(64) }),
  output: z.strictObject({
    available: z.boolean(),
    reason: z.enum(['taken', 'reserved', 'invalid']).optional()
  })
};

export const claimSlug = {
  input: z.strictObject({ slug: SlugSchema }),
  output: z.strictObject({ slug: SlugSchema })
};

export const publishProfile = {
  input: z.strictObject({ profile: PublicProfileInputSchema }),
  output: z.strictObject({ slug: SlugSchema, updatedAt: Instant })
};

export const publishAvailability = {
  input: AvailabilityInputSchema,
  output: z.strictObject({ updatedAt: Instant })
};

/**
 * D280 (BB11, BB12): a short-lived token that opens her draft page on the web, exactly as clients would see it, never
 * bookable. `profile` and `availability` are what `publishProfile` and `publishAvailability` would take.
 */
export const createPagePreview = {
  input: z.strictObject({ profile: PublicProfileInputSchema, availability: AvailabilityInputSchema.optional() }),
  output: z.strictObject({ token: Token, url: z.string(), expiresAt: Instant })
};

export const updateInboxKey = {
  input: z.strictObject({
    inboxKey: InboxKeySchema,
    /** D51: the key being replaced was exposed; it stops accepting envelopes at once instead of after the 24 h grace. */
    compromised: z.boolean().optional()
  }),
  output: z.strictObject({
    keyring: z.array(
      z.strictObject({
        keyId: z.string(),
        createdAt: Instant,
        retiredAt: Instant.optional(),
        /** Retired keys only: the last instant a new envelope for this key is accepted. */
        acceptsUntil: Instant.optional(),
        compromisedAt: Instant.optional()
      })
    )
  })
};

// MARK: - Bookings, requests, waitlist

export const respondBookingRequest = {
  input: z.strictObject({ bookingId: DocId, decision: z.enum(['approve', 'decline']) }),
  output: z.strictObject({ status: z.enum(['confirmed', 'declined', 'needsSubscription']) })
};

export const respondRescheduleRequest = {
  input: z.strictObject({ requestId: DocId, decision: z.enum(['accept', 'decline']) }),
  output: z.strictObject({ status: z.enum(['accepted', 'declined', 'slotTaken']) })
};

export const cancelBookingByOwner = {
  input: z.strictObject({
    bookingId: DocId,
    reason: looseText(200, true).optional(),
    /** JOURNEY-02: who asked for it. "client" when she records that the client called to cancel; default "professional". */
    by: z.enum(['professional', 'client']).optional()
  }),
  output: z.strictObject({ status: z.literal('cancelled') })
};

/** WORK-06: she undoes her own cancellation of a link visit, right after it. */
export const restoreBookingByOwner = {
  input: z.strictObject({ bookingId: DocId }),
  output: z.strictObject({ status: z.literal('confirmed') })
};

/** D183: the options of the visit as the app booked them (the service name is the composed one). */
const ServiceOptionsSnapshot = z.array(z.strictObject({
  id: Uuid, name: text(60), minutes: z.number().int().min(5).max(720),
  price: z.number().min(0).max(1_000_000).multipleOf(0.01).optional()
})).min(1).max(20);

/** WORK-07: she changes the service of a visit the server knows; the start stays, the end follows the new length. */
export const updateBookingByOwner = {
  input: z.strictObject({
    bookingId: DocId,
    // D183: a composed name ("Laser hair removal: Underarm + Upper lip") is longer than a service name.
    serviceName: text(400),
    serviceId: Uuid.optional(),
    /** With options, their minutes added up (`serviceOptions`). */
    serviceMinutes: z.number().int().min(5).max(720),
    serviceOptions: ServiceOptionsSnapshot.optional(),
    addOns: z.array(z.strictObject({
      id: Uuid, name: text(80), minutes: z.number().int().min(1).max(240)
    })).max(20).optional(),
    guestCount: z.number().int().min(0).max(4).optional(),
    timing: z.strictObject({
      prepMinutes: z.number().int().min(0).max(60),
      cleanupMinutes: z.number().int().min(0).max(60),
      processingStartMinutes: z.number().int().min(0).max(720),
      processingMinutes: z.number().int().min(0).max(720)
    }).optional(),
    endsAt: Instant
  }),
  output: z.strictObject({ endsAt: Instant })
};

/**
 * JOURNEY-04: her close of a visit that came from her link reaches the server: Mark completed, a close in Visits to close,
 * a no-show (`completed`, `noShow`), or her undo of that close right after it (`reopened`). The server stores only the
 * booking's `status` (and `updatedAt`): never what was done in the visit, a note, a record, a reason or anything from her
 * client's file (docs/06). A `noShow` here is the visit's state only; the client's count stays with `markNoShow`, per phone.
 */
export const closeBookingByOwner = {
  input: z.strictObject({
    bookingId: DocId,
    outcome: z.enum(['completed', 'noShow', 'reopened'])
  }),
  output: z.strictObject({ status: z.enum(['completed', 'noShow', 'confirmed']) })
};

/** D62-8: she marks that the client confirmed she is coming. */
export const markClientConfirmed = {
  input: z.strictObject({ bookingId: DocId }),
  output: z.strictObject({ clientConfirmedAt: Instant })
};

export const moveBookingByOwner = {
  input: z.strictObject({ bookingId: DocId, startsAt: Instant }),
  output: z.strictObject({ startsAt: Instant, endsAt: Instant })
};

/** "Message <client>" (3.6): the client's own link to change or cancel, for the message she sends herself. */
export const mintManageLink = {
  input: z.strictObject({ bookingId: DocId }),
  output: z.strictObject({ url: z.url().max(300), expiresAt: Instant })
};

/**
 * FORMS-B (D132): one individual link to one form version for one client (`<web>/f/<token>`). `form` is the
 * published version of one of her own forms (Pro); no `form` is the health form (always free). The app makes the
 * `linkId` and keeps which client it is for; the server never learns it.
 */
export const createFormLink = {
  input: z
    .strictObject({
      linkId: Uuid,
      form: PublicFormSchema.optional(),
      /** D188 (G): one of her consents to sign by link (Pro, like her forms: Q5). Never together with `form`. */
      consent: PublicConsentSchema.optional(),
      /**
       * D188 (D, H2.2): the visit the link is sent for, so the page says which appointment it is about. A time and her
       * time zone only: never the client or the service.
       */
      visit: z.strictObject({ startsAt: Instant, timeZone: TimeZoneId }).optional(),
      /**
       * W9, D253 option (3): a health link for a client who gave her health form before. The page opens empty and asks
       * what changed since last time; the earlier answers never travel (they stay on her iPhone, "Update here", D252).
       * A flag only: no date, no answer.
       */
      update: z.literal(true).optional()
    })
    .refine((input) => input.form === undefined || input.consent === undefined, {
      error: 'a link is for a form or for a consent, not both',
      path: ['consent']
    })
    .refine((input) => input.update === undefined || (input.form === undefined && input.consent === undefined), {
      error: 'only a health link asks what changed',
      path: ['update']
    }),
  output: z.strictObject({ url: z.url().max(300), expiresAt: Instant })
};

/** Standard base64 (what Swift's `base64EncodedString` writes), at most the encoded size of `bytes`. */
const base64Of = (bytes: number) =>
  z
    .string()
    .max(Math.ceil(bytes / 3) * 4)
    .regex(/^[A-Za-z0-9+/]*={0,2}$/);

/**
 * D229: the pages of her consent documents (D227), each a JPEG named by its SHA-256. A page with `data` is stored
 * (checked against its hash; the same page again changes nothing); a page without `data` is only asked about, and
 * `missing` lists those the server does not have, so the app sends each page once whatever the number of links.
 * At most `CONSENT.pagesPerCall` pages carry data in one call.
 */
export const putConsentPages = {
  input: z
    .strictObject({
      pages: z
        .array(z.strictObject({ sha256: Sha256Hex, data: base64Of(CONSENT.pageBytes).optional() }))
        .min(1)
        .max(CONSENT.documentPages)
    })
    .superRefine((input, ctx) => {
      if (input.pages.filter((page) => page.data !== undefined).length > CONSENT.pagesPerCall) {
        ctx.addIssue({ code: 'custom', message: 'too many pages with data in one call', path: ['pages'] });
      }
      if (new Set(input.pages.map((page) => page.sha256)).size !== input.pages.length) {
        ctx.addIssue({ code: 'custom', message: 'the same page twice', path: ['pages'] });
      }
    }),
  output: z.strictObject({ missing: z.array(Sha256Hex) })
};

/** FORMS-B: she cancels a link she made; the page then says the link no longer works. */
export const cancelFormLink = {
  input: z.strictObject({ linkId: Uuid }),
  output: OkSchema
};

/** P6 (D230): at most this many links in one `getFormLinkOpens` call (Firestore reads them in one batch). */
export const FORM_LINK_OPENS_PER_CALL = 100;

/**
 * P6 (D230): when the client first opened each of these links of hers. Only opened links of hers come back: a time
 * and the link id, nothing else (never who opened it, from where, or how far she got).
 */
export const getFormLinkOpens = {
  input: z.strictObject({ linkIds: z.array(Uuid).min(1).max(FORM_LINK_OPENS_PER_CALL) }),
  output: z.strictObject({ links: z.array(z.strictObject({ linkId: Uuid, openedAt: Instant })) })
};

/** Registers an appointment added by hand, creates a booking doc with phone/email hashes and mints a manage link. */
export const registerManualBooking = {
  input: z.strictObject({
    appointmentId: Uuid,
    // D183: a composed name ("Laser hair removal: Underarm + Upper lip") is longer than a service name.
    serviceName: text(400),
    serviceId: Uuid.optional(),
    /** With options, their minutes added up (`serviceOptions`). */
    serviceMinutes: z.number().int().min(5).max(720).optional(),
    serviceOptions: ServiceOptionsSnapshot.optional(),
    addOns: z.array(z.strictObject({
      id: Uuid, name: text(80), minutes: z.number().int().min(1).max(240)
    })).max(20).optional(),
    guestCount: z.number().int().min(0).max(4).optional(),
    timing: z.strictObject({
      prepMinutes: z.number().int().min(0).max(60),
      cleanupMinutes: z.number().int().min(0).max(60),
      processingStartMinutes: z.number().int().min(0).max(720),
      processingMinutes: z.number().int().min(0).max(720)
    }).optional(),
    startsAt: Instant,
    endsAt: Instant,
    timeZoneID: TimeZoneId,
    client: z.strictObject({
      name: text(80),
      phone: E164,
      email: Email.optional(),
      locale: LocaleSchema.optional()
    })
  }),
  output: z.strictObject({
    bookingId: DocId,
    url: z.url().max(300),
    expiresAt: Instant
  })
};

export const suggestBookingTime = {
  input: z.strictObject({
    bookingId: DocId,
    startsAt: Instant,
    holdMinutes: z.number().int().min(15).max(1440).optional()
  }),
  output: z.discriminatedUnion('status', [
    z.strictObject({ status: z.literal('suggested'), holdKey: z.string(), holdId: z.string(), expiresAt: Instant }),
    z.strictObject({ status: z.literal('slotTaken') })
  ])
};

export const offerWaitlistSlot = {
  input: z.strictObject({
    waitlistId: DocId,
    serviceId: Uuid,
    /** D183: the options she offers the time for; required for a service with options. */
    optionIds: z.array(Uuid).max(20).optional(),
    addOnIds: z.array(Uuid).max(10).optional(),
    guests: GuestsSchema.optional(),
    startsAt: Instant,
    holdMinutes: z.number().int().min(15).max(1440).optional()
  }),
  output: z.discriminatedUnion('status', [
    z.strictObject({ status: z.literal('offered'), holdKey: z.string(), holdId: z.string(), expiresAt: Instant }),
    z.strictObject({ status: z.literal('slotTaken') })
  ])
};

export const removeWaitlistEntry = {
  input: z.strictObject({ waitlistId: DocId }),
  output: OkSchema
};

export const markNoShow = {
  input: z.strictObject({
    phone: E164,
    action: z.enum(['mark', 'forgive', 'unmark', 'reset']),
    markId: Uuid.optional(),
    markedAt: Instant.optional(),
    bookingId: DocId.optional()
  }),
  output: z.strictObject({ counted: z.number().int() })
};

export const setOnlineBookingStopped = {
  input: z.strictObject({ phone: E164, stopped: z.boolean() }),
  output: OkSchema
};

/**
 * D61: her free registrations are used and she has no plan, as her iPhone decides it (D59). While `hold` is on, a booking
 * from a new phone waits for her as `pendingApproval` (`freeRegistrationsUsed`) instead of being confirmed.
 */
export const setHoldNewClients = {
  input: z.strictObject({ hold: z.boolean() }),
  output: OkSchema
};

// MARK: - Portal

const PortalContent = z.strictObject({
  clientName: text(80),
  upcoming: z
    .array(
      z.strictObject({ serviceName: text(80), startsAt: Instant, endsAt: Instant, timeZoneID: TimeZoneId })
    )
    .max(20)
    .optional(),
  next: z.strictObject({ serviceName: text(80), recommendedDate: LocalDateSchema.optional() }).optional(),
  past: z
    .array(z.strictObject({ serviceName: text(80), date: LocalDateSchema, summary: text(300, true).optional() }))
    .max(100),
  aftercare: z
    .array(
      z.strictObject({
        title: text(120),
        lines: z.array(text(500, true)).max(20),
        date: LocalDateSchema.optional()
      })
    )
    .max(50),
  products: z.array(z.strictObject({ name: text(80), note: text(200).optional() })).max(30),
  rebook: z
    .strictObject({
      serviceId: Uuid,
      /** D183: the options to book again, for a service with options. */
      optionIds: z.array(Uuid).max(20).optional(),
      addOnIds: z.array(Uuid).max(10),
      client: z.strictObject({ name: text(80), phone: E164, email: Email.optional(), locale: LocaleSchema })
    })
    .optional()
});

export type PortalContentInput = z.infer<typeof PortalContent>;

export const publishPortal = {
  input: z.strictObject({
    token: Token,
    clientRef: Uuid,
    revoke: z.boolean().optional(),
    content: PortalContent.optional()
  }),
  output: z.strictObject({ ok: z.literal(true), expiresAt: Instant })
};

// MARK: - Mailbox, devices, deletion

export const getMailboxItem = {
  input: z.strictObject({ itemId: Uuid }),
  output: z.strictObject({
    itemId: Uuid,
    kind: z.enum(MAILBOX_KINDS),
    /** Absent for an item that came through a form link (`formLinkId`). */
    bookingId: z.string().optional(),
    formLinkId: Uuid.optional(),
    createdAt: Instant,
    envelope: EnvelopeSchema
  })
};

export const acknowledgeMailboxItem = {
  input: z.strictObject({ itemId: Uuid }),
  output: OkSchema
};

export const registerDevice = {
  input: z.strictObject({
    fcmToken: z.string().min(20).max(4096),
    platform: z.literal('ios'),
    locale: LocaleSchema.optional(),
    /** D345: this install's own id (a UUID kept on the device). Absent: the device is keyed by its token, as before W6. */
    deviceId: Uuid.optional(),
    /** D345: the Apple model identifier, for her device list. */
    model: DeviceModel.optional()
  }),
  output: OkSchema
};

/** SET-02: her notification choices for the pushes; quiet hours in minutes from local midnight of `timeZoneID`. */
export const setNotificationPrefs = {
  input: z.strictObject({
    newBookings: z.boolean(),
    cancellations: z.boolean(),
    /** D67: her "Client check-ins" switch; off, a new check-in wakes the app without an alert. Absent means on. */
    clientCheckIns: z.boolean().optional(),
    quietHours: z
      .strictObject({ fromMinutes: z.number().int().min(0).max(1439), untilMinutes: z.number().int().min(0).max(1439) })
      .optional(),
    timeZoneID: TimeZoneId
  }),
  output: OkSchema
};

export const unregisterDevice = {
  input: z.strictObject({ fcmToken: z.string().min(20).max(4096) }),
  output: OkSchema
};

export const deleteClientServerData = {
  input: z.strictObject({
    phone: E164.optional(),
    bookingIds: z.array(DocId).max(200).optional(),
    portalClientRef: Uuid.optional(),
    /**
     * D188: the form and consent links her app made for this client (only the app knows whose they are). Each goes
     * with its sealed items and their Storage objects, whether answered or not.
     */
    formLinkIds: z.array(Uuid).max(200).optional()
  }),
  output: z.strictObject({
    deleted: z.strictObject({
      bookings: z.number().int(),
      mailboxItems: z.number().int(),
      requests: z.number().int(),
      waitlist: z.number().int(),
      portals: z.number().int(),
      contacts: z.number().int(),
      formLinks: z.number().int()
    })
  })
};

export const deleteAccount = {
  input: z.strictObject({
    confirm: z.literal(true),
    /** A fresh Sign in with Apple authorization code (D44): the server revokes her Apple grant with it. */
    appleAuthorizationCode: z.string().min(10).max(2048).optional()
  }),
  output: z.strictObject({
    ok: z.literal(true),
    appleRevocation: z.enum(['revoked', 'failed', 'skipped']),
    /** ENTRY-04: confirmed visits still to come that were cancelled, each client e-mailed. */
    cancelledBookings: z.number().int()
  })
};

/**
 * ENTRY-04: for the delete offer step, the confirmed visits still to come that deleting would cancel. L3: `devices`, how
 * many of her devices are signed in (one per push token), for the confirmation; a count only.
 */
export const previewAccountDeletion = {
  input: z.strictObject({}),
  output: z.strictObject({ upcomingBookings: z.number().int(), devices: z.number().int().min(0) })
};
