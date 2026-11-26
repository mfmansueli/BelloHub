// Browser storage is optional: WhatsApp's and Instagram's in-app browsers, private windows and blocked site data
// can make it throw or come back empty. Every read and write is guarded, and the page works without it.
//
// What may be stored (docs/05-DATA-MODEL.md layer C, docs/06 section 3.5):
//   localStorage    the chosen page language, and per page a trusted-device token with the address it was issued for
//                   (lib/trustedDevice.ts; returning clients skip the code, API.md 5.8)
//   sessionStorage  non-clinical booking fields (service, time, name, phone) so a refresh does not lose them
// A health answer, a code, a proof or a manage token is never stored. The routes that handle them import nothing from here.
// Not storage, but kept by the browser all the same: the history entry of Bk-8 / Bk-10 holds createBooking's answer
// (with the new booking's personal link) in `history.state` so a reload shows it again (WEB-16, app/booking/recall.ts).
// It lives as long as that one entry, like the URL of a visited /m/{token} page, and holds no phone, e-mail or answer.
// Cl-7 keeps there only which requests she sent ("copy", "delete") so "Request sent" survives a reload (WEB-19).

export const STORAGE_KEYS = {
  language: 'bh.lang',
  bookingDraft: (slug: string): string => `bh.draft.${slug}`,
  trustedDevice: (slug: string): string => `bh.device.${slug}`,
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
