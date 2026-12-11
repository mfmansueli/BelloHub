// The typed API: one method per function of API.md section 5 that the page calls. Components and the booking
// machine depend on this interface and never on `fetch`, so tests inject a fake. Every call is a POST with the
// request in the body (callable protocol, transport.ts), so a token never appears in a URL (docs/06 section 5).
//
// The token pages need more than `getBooking` / `getPortal` return (her languages, zone, currency, photo), so
// those methods also fetch her public page by slug, once per slug, and hand the screens one composed view.

import { createTransport, type Transport } from './transport';
import {
  bookingView,
  formContext,
  formLinkView,
  parseBookingOutcome,
  parseCancelled,
  parseConsentPage,
  parseConfirmed,
  parseFound,
  parseGate,
  parseHold,
  parseOfferedHold,
  parseLate,
  parseMoved,
  parseProof,
  parsePublicPage,
  parseRequested,
  parseSendCode,
  parseSlots,
  parseWireBooking,
  parseWireFormContext,
  parseWireFormLink,
  parseWirePortal,
  portalView,
} from './parse';
import { ApiError } from './errors';
import type {
  BookingGate,
  BookingOutcome,
  BookingView,
  CancelRequest,
  CreateBookingRequest,
  FindBookingsRequest,
  FormContext,
  FormLinkContext,
  FoundBooking,
  HoldRequest,
  HoldResponse,
  LateResponse,
  MovedResponse,
  OfferedHold,
  PortalView,
  PublicProfile,
  RebookRequest,
  RescheduleAsk,
  RescheduleDirect,
  SealedEnvelope,
  SendCodeResponse,
  SendEmailCodeRequest,
  SlotQuery,
  SlotsResponse,
  WaitlistRequest,
} from './types';
import { config } from '../lib/config';
import { previewToken } from '../app/router';

/**
 * D280: while her page preview is on screen the page may call only these, so no screen of the booking flow it reuses
 * can hold a time, send a code, book, join a waiting list or look up a client, whatever it tries.
 */
const PREVIEW_CALLS: ReadonlySet<string> = new Set(['getPreviewPage', 'getPreviewSlots']);

export interface Api {
  /** Her public page, one request per slug; a failure is forgotten so a retry asks again. */
  getPublicPage(slug: string): Promise<PublicProfile>;
  /** D280: her draft page behind a preview token (5.22), in the shape of her public page. */
  getPreviewPage(token: string): Promise<PublicProfile>;
  forgetPublicPage(slug: string): void;
  getSlots(query: SlotQuery): Promise<SlotsResponse>;
  /** Throws `slotTaken` or `paused` when the hold is not granted. */
  holdSlot(request: HoldRequest): Promise<HoldResponse>;
  /** The waiting-list offer behind `?offer=<holdKey>`; throws `notFound` or `expired` when it is gone. */
  getHold(slug: string, holdKey: string): Promise<OfferedHold>;
  sendEmailCode(request: SendEmailCodeRequest): Promise<SendCodeResponse>;
  /** Returns the single-use proof for `verification: { method: 'email', proof }`. */
  /** SEC-10, SEC-27: the code and the proof are for one page and one purpose. */
  verifyEmailCode(request: { email: string; code: string; slug: string; purpose: 'booking' | 'find' }): Promise<string>;
  createBooking(request: CreateBookingRequest): Promise<BookingOutcome>;
  /** "Forget this device": the server deletes the trusted-device token (5.18); the same answer for an unknown one. */
  forgetDevice(token: string): Promise<void>;
  /** JOURNEY-08: before the code, whether online booking is paused for this browser's own client (5.19). */
  /** SEC-21: the token alone; the server knows the address it was issued for. */
  checkBookingGate(slug: string, device: { token: string }): Promise<BookingGate>;
  joinWaitlist(request: WaitlistRequest): Promise<void>;
  findBookings(request: FindBookingsRequest): Promise<FoundBooking[]>;
  getBooking(token: string): Promise<BookingView>;
  confirmPresence(token: string, client?: { email?: string; phone?: string }): Promise<string>;
  reportLate(token: string, minutes: number): Promise<LateResponse>;
  /** Direct mode only; throws `slotTaken` when the time went meanwhile. */
  rescheduleBooking(request: RescheduleDirect): Promise<MovedResponse>;
  /** Request mode only; throws `slotTaken` when the time went meanwhile. */
  requestReschedule(request: RescheduleAsk): Promise<void>;
  cancelBooking(request: CancelRequest): Promise<{ isLateCancellation: boolean }>;
  rebook(request: RebookRequest): Promise<BookingOutcome>;
  getPortal(token: string): Promise<PortalView>;
  /** The booking, her profile and the published form (absent when she published none) in one context. */
  getFormContext(token: string): Promise<FormContext>;
  /** FORMS-B: what a form link (`/f/{token}`) opens, with her profile from her page. */
  getFormLinkContext(token: string): Promise<FormLinkContext>;
  /** `link: 'form'` when the token is a form link's; a booking's token sends no `link` (the server's default). */
  submitSealed(token: string, envelope: SealedEnvelope, link?: 'booking' | 'form'): Promise<void>;
  /** D227: one page of a consent link's document, a JPEG as base64. */
  getConsentPage(token: string, page: number): Promise<string>;
}

export function createApi(raw: Transport, preview: () => string | null = previewToken): Api {
  const pages = new Map<string, Promise<PublicProfile>>();
  const transport: Transport = {
    ...raw,
    call: (name, data) => (preview() !== null && !PREVIEW_CALLS.has(name) ? Promise.reject(new ApiError('notFound')) : raw.call(name, data)),
  };

  const getPublicPage = (slug: string): Promise<PublicProfile> => {
    let promise = pages.get(slug);
    if (promise === undefined) {
      promise = transport.call('getPublicPage', { slug }).then(parsePublicPage);
      pages.set(slug, promise);
      promise.catch(() => {
        pages.delete(slug);
      });
    }
    return promise;
  };

  const getBooking = async (token: string): Promise<BookingView> => {
    const wire = parseWireBooking(await transport.call('getBooking', { token }));
    const profile = await getPublicPage(wire.slug);
    return bookingView(wire, profile);
  };

  return {
    getPublicPage,
    forgetPublicPage: (slug) => {
      pages.delete(slug);
    },
    getPreviewPage: async (token) => parsePublicPage(await transport.call('getPreviewPage', { token })),
    // In a preview (D280) the same screens ask for her draft's times: the token instead of the slug, and no hold.
    getSlots: async (query) => {
      const token = preview();
      if (token === null) return parseSlots(await transport.call('getSlots', query));
      const { serviceId, optionIds, addOnIds, guests, from, to } = query;
      return parseSlots(await transport.call('getPreviewSlots', { token, serviceId, optionIds, addOnIds, guests, from, to }));
    },
    holdSlot: async (request) => parseHold(await transport.call('holdSlot', request)),
    getHold: async (slug, holdKey) => parseOfferedHold(await transport.call('getHold', { slug, holdKey })),
    sendEmailCode: async (request) => parseSendCode(await transport.call('sendEmailCode', request)),
    verifyEmailCode: async (request) => parseProof(await transport.call('verifyEmailCode', request)),
    createBooking: async (request) => parseBookingOutcome(await transport.call('createBooking', request)),
    forgetDevice: async (token) => {
      await transport.call('forgetDevice', { token });
    },

    checkBookingGate: async (slug, device) => parseGate(await transport.call('checkBookingGate', { slug, device })),
    joinWaitlist: async (request) => {
      await transport.call('joinWaitlist', request);
    },

    findBookings: async (request) => parseFound(await transport.call('findBookings', request)),
    getBooking,
    confirmPresence: async (token, client) => parseConfirmed(await transport.call('confirmPresence', { token, ...(client ? { client } : {}) })),
    reportLate: async (token, minutes) => parseLate(await transport.call('reportLate', { token, minutes })),
    rescheduleBooking: async (request) => parseMoved(await transport.call('rescheduleBooking', request)),
    requestReschedule: async (request) => {
      parseRequested(await transport.call('requestReschedule', request));
    },
    cancelBooking: async (request) => parseCancelled(await transport.call('cancelBooking', request)),
    rebook: async (request) => parseBookingOutcome(await transport.call('rebook', request)),

    getPortal: async (token) => {
      const wire = parseWirePortal(await transport.call('getPortal', { token }));
      return portalView(wire, await getPublicPage(wire.slug));
    },

    getFormContext: async (token) => {
      const booking = await getBooking(token);
      const profile = await getPublicPage(booking.slug);
      let form = null;
      try {
        form = parseWireFormContext(await transport.call('getFormContext', { token }));
      } catch (error) {
        // No health form published: the check-in and the data request still work with the key from her page.
        if (!(error instanceof ApiError && error.code === 'notFound')) throw error;
      }
      return formContext(booking, form, profile.inboxKey);
    },

    getFormLinkContext: async (token) => {
      const wire = parseWireFormLink(await transport.call('getFormLinkContext', { token }));
      return formLinkView(wire, await getPublicPage(wire.slug));
    },

    submitSealed: async (token, envelope, link) => {
      await transport.call('submitSealed', { token, envelope, ...(link === 'form' ? { link } : {}) });
    },

    getConsentPage: async (token, page) => {
      return parseConsentPage(await transport.call('getConsentPage', { token, page }));
    },
  };
}

/** The real API for this build (base URL from the build configuration). No browser-side Firebase SDK (D46). */
export const api: Api = createApi(
  createTransport({ baseUrl: config.apiBase }),
);
