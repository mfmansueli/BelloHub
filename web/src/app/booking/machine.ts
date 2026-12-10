// The booking flow as a state machine (docs/10 section 3): service -> time -> you -> verify -> [questions] ->
// (confirmed | review). Pure: events in, state out, no DOM and no network, so every branch is a unit test.
// The screens only dispatch events and render the state; the server's answer (confirmed, pendingApproval, paused,
// slotTaken) decides the last step, because the page must never learn whether a phone number is already a client.

import type { BookingProof, BookingResult, FirstVisitAnswers, OfferedHold, PublicService } from '../../api/types';
import { EMPTY_ADDRESS, type HomeAddress } from './homeAddress';
import { optionsReady } from './serviceOptions';

export type BookingPhase =
  | 'service'
  | 'time'
  | 'you'
  | 'verify'
  | 'questions'
  | 'confirmed'
  | 'review'
  | 'blocked';

/** The non-clinical choices that may sit in sessionStorage so a refresh does not lose them. */
export interface Draft {
  readonly slug: string;
  readonly serviceId: string | null;
  /** D183: the chosen options of a service that has them; empty otherwise. */
  readonly optionIds: readonly string[];
  readonly addOnIds: readonly string[];
  readonly guests: number;
  /** D116, a `both` page only: "At your home" chosen on Bk-2 (false: at her place, the default). */
  readonly atClientHome: boolean;
  /** D236: the address of a home visit, typed on Bk-2; sealed and sent once the booking exists, never in createBooking. */
  readonly address: HomeAddress;
  /** D236: "Remember on this device" (off by default). */
  readonly rememberAddress: boolean;
  readonly startsAt: string | null;
  /** The browser's own key for its soft hold (API.md 5.3): the same key renews the hold, and converts it on booking. */
  readonly holdKey: string;
  readonly holdExpiresAt: string | null;
  readonly name: string;
  /** The country beside the number; null when none is chosen (an unknown code in an old draft is none, never another). */
  readonly phoneCountry: string | null;
  readonly phoneInput: string;
  /** The number the text means, checked on Bk-5 and set together with it; null while there is none. */
  readonly phoneE164: string | null;
  readonly email: string;
  /** One key for the whole attempt, so a double tap or a retry cannot book twice. */
  readonly idempotencyKey: string;
}

export interface BookingState {
  readonly phase: BookingPhase;
  readonly draft: Draft;
  /** Held in memory only: a code is never stored. A `device` proof is the trusted-device token (lib/trustedDevice.ts). */
  readonly proof: BookingProof | null;
  readonly proofFor: string | null;
  readonly firstVisit: FirstVisitAnswers;
  readonly result: BookingResult | null;
  /** Shown above the times after "that time was just taken". */
  readonly slotTaken: { readonly alternatives: readonly string[] } | null;
}

export type BookingEvent =
  /** Tapping a service on the public page: it is selected on the next screen, but she has not continued yet. */
  | { readonly type: 'preselect'; readonly serviceId: string }
  /** D183: the options picked under the chosen service. */
  | { readonly type: 'setOptions'; readonly optionIds: readonly string[] }
  | { readonly type: 'setAddOns'; readonly addOnIds: readonly string[] }
  | {
      readonly type: 'chooseService';
      readonly serviceId: string;
      /** D183: absent for a service without options. */
      readonly optionIds?: readonly string[];
      readonly addOnIds: readonly string[];
    }
  | { readonly type: 'setGuests'; readonly guests: number }
  /** D116: "Where?" on Bk-2. The time stays: the place does not change how long the visit takes. */
  | { readonly type: 'setWhere'; readonly atClientHome: boolean }
  /** D236: the address fields of a home visit and "Remember on this device". */
  | { readonly type: 'setAddress'; readonly address: HomeAddress; readonly remember: boolean }
  | { readonly type: 'chooseSlot'; readonly startsAt: string; readonly holdExpiresAt: string | null }
  | { readonly type: 'slotTaken'; readonly alternatives: readonly string[] }
  /** She opened a waiting-list offer: the professional already holds this time under `holdKey` (API.md 5.4). */
  | { readonly type: 'acceptOffer'; readonly hold: OfferedHold; readonly holdKey: string }
  | {
      readonly type: 'setDetails';
      readonly name: string;
      readonly phoneCountry: string | null;
      readonly phoneInput: string;
      readonly phoneE164: string;
      readonly email: string;
    }
  /** The phone was edited on Bk-5 and not sent: the number checked before is not hers any more. */
  | { readonly type: 'editPhone'; readonly phoneCountry: string | null; readonly phoneInput: string }
  | { readonly type: 'verified'; readonly proof: BookingProof; readonly target: string | null }
  /** The server would not take the trusted device this time (API.md 5.8): back to the e-mail code. */
  | { readonly type: 'needsCode' }
  | { readonly type: 'setFirstVisit'; readonly answers: FirstVisitAnswers }
  | { readonly type: 'result'; readonly result: BookingResult }
  /** WEB-16: Bk-8 / Bk-10 reloaded or reached with Back and Forward: the result kept in that history entry. */
  | { readonly type: 'recall'; readonly recalled: RecalledResult }
  | { readonly type: 'back' }
  | { readonly type: 'reset' };

/**
 * WEB-16: what Bk-8 and Bk-10 need to be shown again after a reload: the server's answer and the choice it answers.
 * Only the first name of the client, never her phone or e-mail.
 */
export interface RecalledResult {
  readonly result: BookingResult;
  readonly serviceId: string | null;
  /** D183: absent in an entry kept before options existed. */
  readonly optionIds?: readonly string[];
  readonly addOnIds: readonly string[];
  readonly guests: number;
  readonly startsAt: string | null;
  readonly firstName: string;
}

export const EMPTY_FIRST_VISIT: FirstVisitAnswers = { note: '' };

/** A lowercase UUID v4, as the server requires for `idempotencyKey` (API.md section 4). */
export function newIdempotencyKey(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') return crypto.randomUUID();
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  bytes[6] = ((bytes[6] ?? 0) & 0x0f) | 0x40;
  bytes[8] = ((bytes[8] ?? 0) & 0x3f) | 0x80;
  const hex = [...bytes].map((byte) => byte.toString(16).padStart(2, '0')).join('');
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`;
}

/** 16 to 64 random characters (API.md 5.3); not a secret, but never guessable by another tab. */
export function newHoldKey(): string {
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return [...bytes].map((byte) => byte.toString(16).padStart(2, '0')).join('');
}

export function emptyDraft(slug: string, defaultCountry: string | null, idempotencyKey: string = newIdempotencyKey(), holdKey: string = newHoldKey()): Draft {
  return {
    slug,
    serviceId: null,
    optionIds: [],
    addOnIds: [],
    guests: 0,
    atClientHome: false,
    address: EMPTY_ADDRESS,
    rememberAddress: false,
    startsAt: null,
    holdKey,
    holdExpiresAt: null,
    name: '',
    phoneCountry: defaultCountry,
    phoneInput: '',
    phoneE164: null,
    email: '',
    idempotencyKey,
  };
}

export function initialState(draft: Draft): BookingState {
  return { phase: 'service', draft, proof: null, proofFor: null, firstVisit: EMPTY_FIRST_VISIT, result: null, slotTaken: null };
}

const sameSet = (a: readonly string[], b: readonly string[]): boolean => a.length === b.length && a.every((id) => b.includes(id));

/**
 * What a proof was issued for: it is void once the phone or the email changes. The number, not its text: the same number
 * written another way keeps the proof. Without a number there is nothing a proof could be for.
 */
export function proofTarget(draft: Draft): string | null {
  return draft.phoneE164 === null ? null : `${draft.phoneE164}|${draft.email.trim().toLowerCase()}`;
}

export function reduce(state: BookingState, event: BookingEvent): BookingState {
  const { draft } = state;
  switch (event.type) {
    case 'preselect': {
      if (draft.serviceId === event.serviceId) return state;
      return {
        ...state,
        phase: 'service',
        draft: { ...draft, serviceId: event.serviceId, optionIds: [], addOnIds: [], startsAt: null, holdExpiresAt: null },
      };
    }
    case 'setOptions': {
      // Other options mean another length: the chosen time and its hold no longer fit.
      if (sameSet(draft.optionIds, event.optionIds)) return state;
      return { ...state, draft: { ...draft, optionIds: [...event.optionIds], startsAt: null, holdExpiresAt: null } };
    }
    case 'setAddOns': {
      if (sameSet(draft.addOnIds, event.addOnIds)) return state;
      return { ...state, draft: { ...draft, addOnIds: [...event.addOnIds], startsAt: null, holdExpiresAt: null } };
    }
    case 'chooseService': {
      const optionIds = event.optionIds ?? [];
      const changed = draft.serviceId !== event.serviceId || !sameSet(draft.optionIds, optionIds) ||
        !sameSet(draft.addOnIds, event.addOnIds);
      // A different service, options or add-ons means a different total duration: the chosen time and its hold no
      // longer fit.
      const next: Draft = changed
        ? {
            ...draft,
            serviceId: event.serviceId,
            optionIds: [...optionIds],
            addOnIds: [...event.addOnIds],
            startsAt: null,
            holdExpiresAt: null,
          }
        : draft;
      return { ...state, phase: 'time', draft: next, slotTaken: null };
    }
    case 'setGuests': {
      const changed = draft.guests !== event.guests;
      return {
        ...state,
        draft: {
          ...draft,
          guests: event.guests,
          ...(changed ? { startsAt: null, holdExpiresAt: null } : {}),
        },
      };
    }
    case 'setWhere':
      return draft.atClientHome === event.atClientHome ? state : { ...state, draft: { ...draft, atClientHome: event.atClientHome } };
    case 'setAddress':
      return { ...state, draft: { ...draft, address: event.address, rememberAddress: event.remember } };
    case 'chooseSlot':
      return {
        ...state,
        phase: 'you',
        slotTaken: null,
        draft: { ...draft, startsAt: event.startsAt, holdExpiresAt: event.holdExpiresAt },
      };
    case 'acceptOffer':
      // The offer decides the service, add-ons, guests and time; booking with its key converts her hold (5.8).
      return {
        ...state,
        phase: 'you',
        slotTaken: null,
        result: null,
        draft: {
          ...draft,
          serviceId: event.hold.serviceId,
          optionIds: [...(event.hold.optionIds ?? [])],
          addOnIds: [...event.hold.addOnIds],
          guests: event.hold.guests,
          startsAt: event.hold.startsAt,
          holdKey: event.holdKey,
          holdExpiresAt: event.hold.expiresAt,
          idempotencyKey: newIdempotencyKey(),
        },
      };
    case 'slotTaken':
      return {
        ...state,
        phase: 'time',
        slotTaken: { alternatives: event.alternatives },
        draft: { ...draft, startsAt: null, holdExpiresAt: null },
      };
    case 'setDetails': {
      const nextDraft: Draft = {
        ...draft,
        name: event.name,
        phoneCountry: event.phoneCountry,
        phoneInput: event.phoneInput,
        phoneE164: event.phoneE164,
        email: event.email,
      };
      const stale = state.proof !== null && state.proofFor !== proofTarget(nextDraft);
      return { ...state, draft: nextDraft, ...(stale ? { proof: null, proofFor: null } : {}) };
    }
    case 'editPhone':
      // Without its number the later steps send her back here, so the browser's Forward cannot use the old one. The
      // proof stays until the details are sent: the same number written another way keeps it.
      return draft.phoneInput === event.phoneInput && draft.phoneCountry === event.phoneCountry
        ? state
        : { ...state, draft: { ...draft, phoneCountry: event.phoneCountry, phoneInput: event.phoneInput, phoneE164: null } };
    case 'verified':
      if (event.target === null) return state;
      return { ...state, phase: 'questions', proof: event.proof, proofFor: event.target };
    case 'needsCode':
      return { ...state, phase: 'verify', proof: null, proofFor: null };
    case 'setFirstVisit':
      return { ...state, firstVisit: event.answers };
    case 'result': {
      const result = event.result;
      switch (result.status) {
        case 'confirmed':
          return { ...state, phase: 'confirmed', result };
        case 'pendingApproval':
          return { ...state, phase: 'review', result };
        case 'paused':
          return { ...state, phase: 'blocked', result };
        case 'slotTaken':
          return reduce(state, { type: 'slotTaken', alternatives: result.alternatives });
      }
      return state;
    }
    case 'recall': {
      const { result, serviceId, optionIds, addOnIds, guests, startsAt, firstName } = event.recalled;
      if (result.status === 'slotTaken') return state;
      const recalledDraft = { ...draft, serviceId, optionIds: optionIds ?? [], addOnIds, guests, startsAt, name: firstName };
      return reduce({ ...state, draft: recalledDraft }, { type: 'result', result });
    }
    case 'back':
      return { ...state, phase: backOf(state.phase) };
    case 'reset':
      return initialState(emptyDraft(draft.slug, draft.phoneCountry));
  }
}

function backOf(phase: BookingPhase): BookingPhase {
  switch (phase) {
    case 'time':
      return 'service';
    case 'you':
      return 'time';
    case 'verify':
      return 'you';
    case 'questions':
      return 'you';
    default:
      return phase;
  }
}

/** The five segments of the progress bar (docs/10 section 3). */
export const FLOW_STEPS = 5;

export function stepNumber(phase: BookingPhase): number {
  switch (phase) {
    case 'service':
      return 1;
    case 'time':
      return 2;
    case 'you':
      return 3;
    case 'verify':
      return 4;
    default:
      return 5;
  }
}

export type FlowStep = 'service' | 'time' | 'you' | 'verify' | 'questions' | 'booked' | 'review';

/** The step a person may be on, given what she has already chosen. Returns where to send her when she is too early. */
/**
 * The furthest step the draft allows. With `services` (her page), a service that has options counts only once a valid
 * choice of them is made (D183): a saved draft whose option was removed goes back to the service step.
 */
export function allowedStep(step: FlowStep, state: BookingState, services?: readonly PublicService[]): FlowStep {
  const { draft } = state;
  const chosen = services?.find((service) => service.id === draft.serviceId);
  const hasService = draft.serviceId !== null && (services === undefined || (chosen !== undefined && optionsReady(chosen, draft.optionIds)));
  const hasSlot = draft.startsAt !== null;
  // D46: the e-mail is required, because it is the only thing the page verifies.
  const hasDetails = draft.name.trim() !== '' && draft.phoneE164 !== null && draft.email.trim() !== '';
  switch (step) {
    case 'service':
      return 'service';
    case 'time':
      return hasService ? 'time' : 'service';
    case 'you':
      return !hasService ? 'service' : hasSlot ? 'you' : 'time';
    case 'verify':
      return !hasService ? 'service' : !hasSlot ? 'time' : hasDetails ? 'verify' : 'you';
    case 'questions':
      return state.proof !== null && draft.phoneE164 !== null ? 'questions' : !hasService ? 'service' : !hasSlot ? 'time' : hasDetails ? 'verify' : 'you';
    case 'booked':
      return state.result?.status === 'confirmed' ? 'booked' : 'service';
    case 'review':
      return state.result?.status === 'pendingApproval' || state.result?.status === 'paused' ? 'review' : 'service';
  }
}
