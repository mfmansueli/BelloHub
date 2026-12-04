// D177: the booking confirmation asks a client for a photo of herself at most once. It does not ask when:
//   - her professional's app already has a photo of her: the links the app sends for such a client carry `f=1`
//     (read once, when the page loads, and kept for this tab in sessionStorage, so a reload keeps it);
//   - a photo was already sent from this device for this page (localStorage).
// Both are kept as "1" under `bh.photoSent.<key>` / `bh.photoKnown.<key>`, where the key is the first 12 hex digits of
// SHA-256 of the page's address, so the storage does not list the professionals she books with. Never her name, phone
// or photo. Storage can be missing (in-app browsers, private windows): then the page simply asks.

import { readLocal, readSession, STORAGE_KEYS, writeLocal, writeSession } from './storage';

/** True when the link says her professional already has her photo (`?f=1`). */
export function linkSaysPhotoKnown(search: string): boolean {
  return new URLSearchParams(search).get('f') === '1';
}

/** The first part of a path, lower-cased: the page's address on a booking route (`/maria/booked` -> `maria`). */
export function firstSegment(pathname: string): string {
  return (pathname.split('/').find((part) => part !== '') ?? '').toLowerCase();
}

/** The page the app's `f=1` link opened, read once when the page loads (moving between steps drops the query). */
const linkedPage: string | null =
  typeof window !== 'undefined' && linkSaysPhotoKnown(window.location.search) ? firstSegment(window.location.pathname) : null;

/** The first 12 hex digits of SHA-256 of the page's address; null when this browser has no WebCrypto. */
export async function slugKey(slug: string): Promise<string | null> {
  try {
    const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(slug)));
    return Array.from(digest.slice(0, 6), (byte) => byte.toString(16).padStart(2, '0')).join('');
  } catch {
    return null;
  }
}

/** Whether the confirmation may offer to send a photo: not when the link or this device says it is not needed. */
export async function shouldAskForPhoto(slug: string): Promise<boolean> {
  const key = await slugKey(slug);
  if (linkedPage === slug) {
    if (key !== null) writeSession(STORAGE_KEYS.photoKnown(key), '1');
    return false;
  }
  if (key === null) return true;
  return readLocal(STORAGE_KEYS.photoSent(key)) !== '1' && readSession(STORAGE_KEYS.photoKnown(key)) !== '1';
}

/** Remembers on this device that a photo went to this page, so the next booking does not ask again. */
export async function rememberPhotoSent(slug: string): Promise<void> {
  const key = await slugKey(slug);
  if (key !== null) writeLocal(STORAGE_KEYS.photoSent(key), '1');
}
