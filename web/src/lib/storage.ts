// Browser storage is optional: WhatsApp's and Instagram's in-app browsers, private windows and blocked site data
// can make it throw or come back empty. Every read and write is guarded, and the page works without it.
//
// What may be stored (docs/05-DATA-MODEL.md layer C, docs/06 section 3.5):
//   localStorage    the chosen page language, and per page a trusted-device token with a hash of the address it was
//                   issued for, never the address (lib/trustedDevice.ts, SEC-21: removed when read after it expired;
//                   returning clients skip the code, API.md 5.8), and per page "a photo was sent from this device" (lib/photoAsk.ts, D177: "1" under a hash of the page's address, nothing else),
//                   and the address of a home visit only when she ticked "Remember on this device" (D236,
//                   lib/rememberedAddress.ts; unticking it removes it)
//   sessionStorage  non-clinical booking fields (service, time, name, phone, e-mail, the address of a home visit) so a
//                   refresh does not lose them, removed when the booking is made, and per
//                   page "her app says this client has a photo" (the `f=1` of the link, D177; "1" under the same hash)
// A health answer, a code, a proof or a manage token is never stored. The routes that handle them import nothing from here.
// Not storage, but kept by the browser all the same: the history entry of Bk-8 / Bk-10 holds createBooking's answer
// (with the new booking's personal link) in `history.state` so a reload shows it again (WEB-16, app/booking/recall.ts).
// It lives as long as that one entry, like the URL of a visited /m/{token} page, and holds no phone, e-mail or answer.
// Cl-7 keeps there only which requests she sent ("copy", "delete") so "Request sent" survives a reload (WEB-19).

export const STORAGE_KEYS = {
  language: 'bh.lang',
  bookingDraft: (slug: string): string => `bh.draft.${slug}`,
  trustedDevice: (slug: string): string => `bh.device.${slug}`,
  /** D177: `slugKey` is the first 12 hex digits of SHA-256 of the page's address (lib/photoAsk.ts). */
  photoSent: (slugKey: string): string => `bh.photoSent.${slugKey}`,
  photoKnown: (slugKey: string): string => `bh.photoKnown.${slugKey}`,
  /** D236: only with "Remember on this device" ticked. */
  homeAddress: 'bh.homeAddress',
} as const;

function safe<T>(action: () => T, fallback: T): T {
  try {
    return action();
  } catch {
    return fallback;
  }
}

export function readLocal(key: string): string | null {
  return safe(() => window.localStorage.getItem(key), null);
}

export function writeLocal(key: string, value: string): void {
  safe(() => {
    window.localStorage.setItem(key, value);
  }, undefined);
}

export function removeLocal(key: string): void {
  safe(() => {
    window.localStorage.removeItem(key);
  }, undefined);
}

export function readSession(key: string): string | null {
  return safe(() => window.sessionStorage.getItem(key), null);
}

export function writeSession(key: string, value: string): void {
  safe(() => {
    window.sessionStorage.setItem(key, value);
  }, undefined);
}

export function removeSession(key: string): void {
  safe(() => {
    window.sessionStorage.removeItem(key);
  }, undefined);
}
