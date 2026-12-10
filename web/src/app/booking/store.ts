// The booking state of one professional's page, with the non-clinical draft kept in sessionStorage so a refresh does
// not lose it (docs/05 layer C, docs/10 section 3). The address of a home visit (D236) is kept there too, like her
// name and phone, and goes with the draft once the booking is made. A code, a proof, an answer to a first-visit question and the
// server's result stay in memory only.

import { createStore, useStore, type Store } from '../store';
import { toPhoneCountry } from '../../lib/phone/countries';
import { isCanonicalPhone } from '../../lib/phone/shape';
import { STORAGE_KEYS, readSession, removeSession, writeSession } from '../../lib/storage';
import { reduce, initialState, emptyDraft, type BookingEvent, type BookingState, type Draft } from './machine';
import { parseAddress } from './homeAddress';

const stores = new Map<string, Store<BookingState>>();

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

const str = (value: unknown, fallback = ''): string => (typeof value === 'string' ? value : fallback);
/** A country that is not offered any more is none: the list never picks another one for her. */
const phoneCountry = (value: unknown, fallback: string): string | null => toPhoneCountry(value === undefined ? fallback : value);
const canonicalPhone = (value: unknown): string | null => (typeof value === 'string' && isCanonicalPhone(value) ? value : null);
const nullableStr = (value: unknown): string | null => (typeof value === 'string' ? value : null);

/** Reads a stored draft defensively: anything unexpected is dropped, never trusted. */
export function parseDraft(text: string | null, slug: string, defaultCountry: string): Draft {
  const fresh = emptyDraft(slug, toPhoneCountry(defaultCountry));
  if (text === null) return fresh;
  try {
    const parsed: unknown = JSON.parse(text);
    if (!isRecord(parsed) || parsed['v'] !== 1 || !isRecord(parsed['draft'])) return fresh;
    const stored = parsed['draft'];
    if (stored['slug'] !== slug) return fresh;
    const ids = (value: unknown): string[] => (Array.isArray(value) ? value.filter((id): id is string => typeof id === 'string') : []);
    const addOns = Array.isArray(stored['addOnIds']) ? stored['addOnIds'].filter((id): id is string => typeof id === 'string') : [];
    const guests = typeof stored['guests'] === 'number' && stored['guests'] >= 0 && stored['guests'] <= 2 ? stored['guests'] : 0;
    return {
      slug,
      serviceId: nullableStr(stored['serviceId']),
      // Absent in a draft from before D183. An option she removed since is dropped where the page reads it.
      optionIds: ids(stored['optionIds']),
      addOnIds: addOns,
      guests,
      atClientHome: stored['atClientHome'] === true,
      address: parseAddress(stored['address']),
      rememberAddress: stored['rememberAddress'] === true,
      startsAt: nullableStr(stored['startsAt']),
      holdKey: /^[A-Za-z0-9_-]{16,64}$/.test(str(stored['holdKey'])) ? str(stored['holdKey']) : fresh.holdKey,
      holdExpiresAt: nullableStr(stored['holdExpiresAt']),
      name: str(stored['name']),
      phoneCountry: phoneCountry(stored['phoneCountry'], defaultCountry),
      phoneInput: str(stored['phoneInput']),
      // Missing in a draft from before this field: she goes back to Bk-5 with her text (allowedStep).
      phoneE164: canonicalPhone(stored['phoneE164']),
      email: str(stored['email']),
      idempotencyKey: str(stored['idempotencyKey'], fresh.idempotencyKey),
    };
  } catch {
    return fresh;
  }
}

export function serializeDraft(draft: Draft): string {
  return JSON.stringify({ v: 1, draft });
}

export function bookingStore(slug: string, defaultCountry: string): Store<BookingState> {
  let store = stores.get(slug);
  if (store === undefined) {
    const draft = parseDraft(readSession(STORAGE_KEYS.bookingDraft(slug)), slug, defaultCountry);
    const created = createStore<BookingState>(initialState(draft));
    created.subscribe(() => {
      const state = created.get();
      if (state.phase === 'confirmed' || state.phase === 'review') {
        // A finished attempt: the next visit starts clean and a refresh cannot rebook.
        removeSession(STORAGE_KEYS.bookingDraft(slug));
      } else {
        writeSession(STORAGE_KEYS.bookingDraft(slug), serializeDraft(state.draft));
      }
    });
    store = created;
    stores.set(slug, created);
  }
  return store;
}

export function dispatchBooking(slug: string, defaultCountry: string, event: BookingEvent): void {
  bookingStore(slug, defaultCountry).update((state) => reduce(state, event));
}

export function useBooking(slug: string, defaultCountry: string): readonly [BookingState, (event: BookingEvent) => void] {
  const store = bookingStore(slug, defaultCountry);
  const state = useStore(store);
  return [
    state,
    (event) => {
      store.update((current) => reduce(current, event));
    },
  ];
}
