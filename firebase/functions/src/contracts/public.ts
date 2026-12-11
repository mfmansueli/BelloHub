// Public and token functions (API.md section 5): the web booking app.

import { z } from 'zod';

import {
  CancellationPolicySchema,
  E164,
  Email,
  EnvelopeSchema,
  GuestsSchema,
  HoldKey,
  InboxKeySchema,
  Instant,
  LocalDateSchema,
  LocaleSchema,
  NewPhone,
  OkSchema,
  SlotResultAlternatives,
  SlugSchema,
  TimeZoneId,
  Token,
  Uuid,
  BookingVerificationSchema,
  ReferenceCode,
  VerificationSchema,
  looseText,
  text
} from './common.js';
import { CONSENT } from '../config/limits.js';
import { PublicConsentSchema, PublicFormSchema } from './forms.js';
import { PublicLocationSchema, PublicProfileSchema } from './profile.js';

const RulesText = z.partialRecord(LocaleSchema, z.string());
const BookingStatus = z.enum(['confirmed', 'pendingApproval', 'cancelledByClient', 'cancelledByPro', 'declined', 'completed', 'noShow']);

// MARK: - Page and slots

export const getPublicPage = {
  input: z.strictObject({ slug: SlugSchema }),
  output: z.strictObject({
    profile: PublicProfileSchema,
    intakeAvailable: z.boolean(),
    features: z.strictObject({ whatsAppAutomation: z.boolean(), smsCallingCodes: z.array(z.string()) }),
    serverTime: Instant
  })
};

export const getSlots = {
  input: z.strictObject({
    slug: SlugSchema,
    // A manual booking uses this sentinel on its manage page; with rescheduleToken the stored offer is authoritative.
    serviceId: z.union([Uuid, z.literal('manual')]),
    /** D183: the chosen options of a service that has options (one, or several for "one or more"). */
    optionIds: z.array(Uuid).max(20).optional(),
    addOnIds: z.array(Uuid).max(10).optional(),
    guests: GuestsSchema.optional(),
    from: LocalDateSchema,
    to: LocalDateSchema,
    holdKey: HoldKey.optional(),
    rescheduleToken: Token.optional()
  }),
  output: z.strictObject({
    timeZoneID: TimeZoneId,
    durationMinutes: z.number().int(),
    paused: z.boolean(),
    // D56: `slots` is what the page shows first; `more` holds the other free starts ("Show all times").
    days: z.array(z.strictObject({ date: LocalDateSchema, slots: z.array(Instant), more: z.array(Instant).optional() }))
  })
};

/**
 * D280 (BB11, BB12): her draft page behind a preview token (`createPagePreview`), in the shape of `getPublicPage`, so
 * the web renders it with the same screens. `preview` is always true; `expiresAt` is when the token stops working.
 */
export const getPreviewPage = {
  input: z.strictObject({ token: Token }),
  output: getPublicPage.output.extend({ preview: z.literal(true), expiresAt: Instant })
};

/** D280: `getSlots` for her draft (its hours and rules), her real bookings and holds still taken. Nothing can be held. */
export const getPreviewSlots = {
  input: getSlots.input.omit({ slug: true, holdKey: true, rescheduleToken: true }).extend({ token: Token }),
  output: getSlots.output
};

const offerFields = {
  slug: SlugSchema,
  serviceId: Uuid,
  /**
   * D183: the chosen options. Required (at least one) for a service with options, exactly one unless the service is
   * "one or more"; absent for a service without options. The server computes the length and the price from them.
   */
  optionIds: z.array(Uuid).max(20).optional(),
  addOnIds: z.array(Uuid).max(10).optional(),
  guests: GuestsSchema.optional()
};

export const holdSlot = {
  input: z.strictObject({ ...offerFields, startsAt: Instant, holdKey: HoldKey }),
  output: z.discriminatedUnion('status', [
    z.strictObject({ status: z.literal('held'), holdId: z.string(), expiresAt: Instant }),
    SlotResultAlternatives,
    z.strictObject({ status: z.literal('paused') })
  ])
};

export const getHold = {
  input: z.strictObject({ slug: SlugSchema, holdKey: HoldKey }),
  output: z.strictObject({
    serviceId: Uuid,
    /** D183: only when the held service has options. */
    optionIds: z.array(Uuid).optional(),
    addOnIds: z.array(Uuid),
    guests: z.number().int(),
    startsAt: Instant,
    endsAt: Instant,
    expiresAt: Instant
  })
};

// MARK: - Verification

export const sendEmailCode = {
  input: z.strictObject({
    slug: SlugSchema,
    email: Email,
    locale: LocaleSchema,
    purpose: z.enum(['booking', 'find']),
    /** The browser's hold key: a soft hold under it is extended to cover the code's 10 minutes. */
    holdKey: HoldKey.optional()
  }),
  output: z.strictObject({ resendAfterSeconds: z.literal(30), expiresInSeconds: z.literal(1800) })
};

export const verifyEmailCode = {
  // SEC-10, SEC-27: a code is for one page and one purpose, and so is the proof it turns into.
  input: z.strictObject({ slug: SlugSchema, email: Email, code: z.string().regex(/^\d{6}$/), purpose: z.enum(['booking', 'find']) }),
  output: z.strictObject({ proof: z.string(), expiresInSeconds: z.literal(1800) })
};

// MARK: - Booking

const ClientSchema = z.strictObject({ name: text(80), phone: NewPhone, email: Email.optional(), locale: LocaleSchema });

export const createBooking = {
  input: z.strictObject({
    ...offerFields,
    startsAt: Instant,
    client: ClientSchema,
    note: looseText(300, true).optional(),
    /**
     * D116: "At your home" on a `both` page. Forced true on a `clientHomes` page; true on a studio page is refused
     * (`INVALID_ARGUMENT`, field `atClientHome`). No address goes with it: she asks the client herself.
     */
    atClientHome: z.boolean().optional(),
    verification: BookingVerificationSchema,
    idempotencyKey: Uuid,
    holdKey: HoldKey.optional()
  }),
  output: z.discriminatedUnion('status', [
    z.strictObject({
      status: z.enum(['confirmed', 'pendingApproval']),
      bookingId: z.string(),
      manageToken: Token,
      startsAt: Instant,
      endsAt: Instant,
      timeZoneID: TimeZoneId,
      serviceName: z.string(),
      emailSent: z.boolean(),
      /** Only for `verification.method == 'whatsapp'`: the code the client sends the professional on WhatsApp. */
      reference: ReferenceCode.optional(),
      /**
       * A request only: when it is released if she has not answered (`whatsapp`: 24 hours; verified: 48 hours,
       * CROSS-SYSTEM-12; or the visit's start, whichever comes first).
       */
      requestExpiresAt: Instant.optional(),
      /**
       * A request only (JOURNEY-06): why it waits, coarse. `newClient` (her first booking; also when the free
       * registrations are used up, which the page never learns, D42) or `personal` (she confirms this client's
       * bookings personally). Never a count.
       */
      approval: z.enum(['newClient', 'personal']).optional(),
      /** Only on a confirmed booking verified by an e-mail code: a trusted-device token for this page and this e-mail. */
      deviceToken: Token.optional(),
      deviceTokenExpiresAt: Instant.optional(),
      /** D116: the booking is a home visit (absent: at her place). */
      atClientHome: z.literal(true).optional()
    }),
    SlotResultAlternatives,
    z.strictObject({
      status: z.literal('paused'),
      pausedUntil: Instant.optional(),
      /** JOURNEY-20: paused for her because of the no-show limit (not by hand, not for everyone). Never a count. */
      cause: z.enum(['noShows']).optional()
    })
  ])
};

/** Revokes a trusted-device token ("Forget this device"). Always `ok`, whether or not the token existed. */
export const forgetDevice = {
  input: z.strictObject({ token: Token }),
  output: OkSchema
};

/**
 * JOURNEY-08 (SV-02): before the e-mail code, a browser that already verified an address on this page (its
 * trusted-device token, 5.8) learns whether online booking is paused for the client that token belongs to (the no-show
 * limit with "Pause online booking", or booking stopped by hand). Only that browser's own client is answered, never a
 * typed phone, so nobody can test numbers. A page paused for everyone is already on getPublicPage and is not repeated.
 */
export const checkBookingGate = {
  // SEC-21: the token alone (the page no longer keeps the address); an address, when sent, must still be the token's.
  input: z.strictObject({ slug: SlugSchema, device: z.strictObject({ token: Token, email: Email.optional() }) }),
  output: z.strictObject({ paused: z.boolean(), cause: z.literal('noShows').optional() })
};

export const findBookings = {
  input: z.strictObject({
    slug: SlugSchema,
    // A lookup of what is stored, not new data: an old number with a code no country uses can still be looked for.
    phone: E164.optional(),
    email: Email.optional(),
    verification: VerificationSchema
  }),
  output: z.strictObject({
    bookings: z.array(
      z.strictObject({
        bookingId: z.string(),
        manageToken: Token,
        serviceName: z.string(),
        startsAt: Instant,
        endsAt: Instant,
        timeZoneID: TimeZoneId,
        status: z.enum(['confirmed', 'pendingApproval'])
      })
    )
  })
};

export const joinWaitlist = {
  input: z.strictObject({
    slug: SlugSchema,
    serviceId: Uuid.optional(),
    name: text(80),
    phone: NewPhone,
    locale: LocaleSchema,
    dayFrom: LocalDateSchema,
    dayTo: LocalDateSchema
  }),
  output: OkSchema
};

// MARK: - By manage token

export const getBooking = {
  input: z.strictObject({ token: Token }),
  output: z.strictObject({
    bookingId: z.string(),
    status: BookingStatus,
    phase: z.enum(['upcoming', 'inProgress', 'past']),
    slug: SlugSchema,
    professional: z.strictObject({
      displayName: z.string(),
      businessName: z.string().optional(),
      whatsappE164: E164.optional()
    }),
    service: z.strictObject({ id: Uuid, name: z.string() }),
    /** D183: the options booked (the service name is already the composed one). Absent without options. */
    serviceOptions: z.array(z.strictObject({ id: Uuid, name: z.string(), minutes: z.number().int() })).optional(),
    /** D184: the first session of a package: its sessions and rhythm, for "1st of 10 sessions". */
    package: z.strictObject({ sessions: z.number().int(), intervalWeeks: z.number().int() }).optional(),
    addOns: z.array(z.strictObject({ id: Uuid, name: z.string(), minutes: z.number().int() })),
    guestCount: z.number().int(),
    startsAt: Instant,
    endsAt: Instant,
    durationMinutes: z.number().int(),
    timeZoneID: TimeZoneId,
    serverTime: Instant,
    client: z.strictObject({ name: z.string() }),
    /** WEB-12: which contacts the booking already holds (booleans only, never the values), so "Will you be there?" asks only for a missing one. */
    contact: z.strictObject({ hasEmail: z.boolean(), hasPhone: z.boolean() }),
    /** D47: the policy in force when the booking was made. */
    policy: CancellationPolicySchema,
    rulesText: RulesText,
    /** D47: under the no-show policy of booking time, a late cancellation counts as a missed visit. */
    lateCancelCounts: z.boolean(),
    /** D47: the no-show limit of booking time, only when that policy was on (the page may state it then). */
    noShowLimit: z.number().int().optional(),
    actions: z.strictObject({
      cancel: z.enum(['free', 'allowedWithWarning', 'askByMessage', 'unavailable']),
      reschedule: z.enum(['direct', 'request', 'message', 'unavailable']),
      isInsideFreeWindow: z.boolean(),
      hoursUntilStart: z.number(),
      cancellationWouldBeLate: z.boolean(),
      canConfirmPresence: z.boolean(),
      canReportLate: z.boolean()
    }),
    clientConfirmedAt: Instant.optional(),
    lateByMinutes: z.number().int().optional(),
    rescheduleCount: z.number().int(),
    pendingReschedule: z
      .strictObject({ requestedStart: Instant, status: z.enum(['pending', 'declined']) })
      .optional(),
    intakeRequired: z.boolean(),
    /** Where she works: for a confirmed booking, or always when she put it on her booking page. Never for a home visit. */
    location: PublicLocationSchema.optional(),
    /** D116: a home visit: she messages the client for the address (no address is stored). */
    atClientHome: z.literal(true).optional(),
    tokenExpiresAt: Instant
  })
};

export const confirmPresence = {
  input: z.strictObject({
    token: Token,
    client: z.strictObject({
      email: Email.optional(),
      phone: NewPhone.optional()
    }).optional()
  }),
  output: z.strictObject({
    clientConfirmedAt: Instant,
    email: Email.optional(),
    phone: E164.optional()
  })
};

export const reportLate = {
  input: z.strictObject({
    token: Token,
    minutes: z.union([z.literal(10), z.literal(15), z.literal(20), z.literal(30)])
  }),
  output: z.strictObject({ lateByMinutes: z.number().int(), reportedAt: Instant })
};

export const cancelBooking = {
  input: z.strictObject({
    token: Token,
    reason: looseText(200, true).optional(),
    acceptLateWarning: z.boolean().optional()
  }),
  output: z.strictObject({ status: z.literal('cancelled'), isLateCancellation: z.boolean() })
};

export const rescheduleBooking = {
  input: z.strictObject({ token: Token, startsAt: Instant }),
  output: z.discriminatedUnion('status', [
    z.strictObject({
      status: z.literal('moved'),
      startsAt: Instant,
      endsAt: Instant,
      rescheduleCount: z.number().int()
    }),
    SlotResultAlternatives
  ])
};

export const requestReschedule = {
  input: z.strictObject({ token: Token, startsAt: Instant, note: looseText(300, true).optional() }),
  output: z.discriminatedUnion('status', [z.strictObject({ status: z.literal('requested') }), SlotResultAlternatives])
};

export const rebook = {
  input: z.strictObject({
    token: Token,
    serviceId: Uuid.optional(),
    /** D183: the options to book; absent repeats the earlier booking's when the service is the same. */
    optionIds: z.array(Uuid).max(20).optional(),
    addOnIds: z.array(Uuid).max(10).optional(),
    startsAt: Instant,
    idempotencyKey: Uuid
  }),
  output: createBooking.output
};

// MARK: - Sealed mailbox (client side)

export const getFormContext = {
  input: z.strictObject({ token: Token }),
  output: z.strictObject({
    bookingId: z.string(),
    professional: z.strictObject({ displayName: z.string() }),
    formVersion: z.number().int(),
    template: z.record(z.string(), z.unknown()),
    inboxKey: InboxKeySchema,
    intakeCompletedWithinMonths: z.boolean(),
    /** RECORDS-TREATMENT-03: the check-in page (Cl-5) is open: the visit took place and its links have not lapsed. */
    checkIn: z.strictObject({ available: z.boolean() })
  })
};

export const submitSealed = {
  input: z.strictObject({
    token: Token,
    envelope: EnvelopeSchema,
    /** FORMS-B: which kind of link `token` is. Absent means `booking`, so pages that predate form links keep working. */
    link: z.enum(['booking', 'form']).optional()
  }),
  output: OkSchema
};

/**
 * FORMS-B (D132): what the page of an individual form link (`<web>/f/<token>`) needs to show and seal it: her name and
 * languages, her PUBLIC key, whether the link was already answered, and the questions (one of her own forms, or her
 * current health form). Nothing about the client: the server does not know who the link is for.
 */
export const getFormLinkContext = {
  input: z.strictObject({ token: Token }),
  output: z.strictObject({
    linkId: Uuid,
    /** Her current public address, so the page can load her page (photo, languages) like the portal does. */
    slug: SlugSchema,
    professional: z.strictObject({
      displayName: z.string(),
      businessName: z.string().optional(),
      whatsappE164: E164.optional(),
      /** The languages of her page: the page picks the reader's among them. */
      locales: z.array(LocaleSchema)
    }),
    inboxKey: InboxKeySchema,
    expiresAt: Instant,
    answered: z.boolean(),
    /** P9 (W8b, D254): when the one answer arrived, a time only; absent while the link is open. */
    answeredAt: Instant.optional(),
    /** D188 (D): the visit the link was sent for (a time and her time zone), so the page names the appointment. */
    visit: z.strictObject({ startsAt: Instant, timeZone: z.string() }).optional(),
    content: z.discriminatedUnion('kind', [
      z.strictObject({ kind: z.literal('custom'), form: PublicFormSchema }),
      /** W9 (D253 option 3): `update`, the client gave a health form before: the page asks what changed. */
      z.strictObject({
        kind: z.literal('health'),
        formVersion: z.number().int(),
        template: z.record(z.string(), z.unknown()),
        update: z.literal(true).optional()
      }),
      /** D188 (G): one of her consents, to read, agree to and sign (D191). */
      z.strictObject({ kind: z.literal('consent'), consent: PublicConsentSchema })
    ])
  })
};

/**
 * D227, D229: one page of the document of a consent link, as the app drew it (a JPEG, base64). Only an open link to a
 * consent with a document serves its pages; anything else is NOT_FOUND.
 */
export const getConsentPage = {
  input: z.strictObject({ token: Token, page: z.number().int().min(0).max(CONSENT.documentPages - 1) }),
  output: z.strictObject({ contentType: z.literal('image/jpeg'), data: z.string() })
};

// MARK: - Portal

export const getPortal = {
  input: z.strictObject({ token: Token }),
  output: z.strictObject({
    slug: SlugSchema,
    professional: z.strictObject({
      displayName: z.string(),
      businessName: z.string().optional(),
      whatsappE164: E164.optional()
    }),
    clientName: z.string(),
    upcoming: z.array(
      z.strictObject({ serviceName: z.string(), startsAt: Instant, endsAt: Instant, timeZoneID: TimeZoneId })
    ),
    next: z.strictObject({ serviceName: z.string(), recommendedDate: LocalDateSchema.optional() }).optional(),
    past: z.array(z.strictObject({ serviceName: z.string(), date: LocalDateSchema, summary: z.string().optional() })),
    aftercare: z.array(z.strictObject({ title: z.string(), lines: z.array(z.string()), date: LocalDateSchema.optional() })),
    products: z.array(z.strictObject({ name: z.string(), note: z.string().optional() })),
    rebook: z.strictObject({ serviceId: Uuid, optionIds: z.array(Uuid).optional(), addOnIds: z.array(Uuid) }).optional(),
    expiresAt: Instant
  })
};
