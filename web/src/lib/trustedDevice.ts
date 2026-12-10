// "Returning clients skip the code" (API.md 5.8, `device`): after a booking confirmed with an e-mail code the server
// hands this browser a token for that page and that address. It sits in localStorage under `bh.device.<slug>`, guarded
// like every storage call: an in-app browser that blocks storage simply asks for a code every time.
//
// The token is the only secret the page keeps. It proves nothing but "this browser verified this address on this page
// before"; it never opens a booking. "Forget this device" on the management page removes it here and on the server.
// SEC-21: the address itself is not kept, only a SHA-256 of the page, the token and the address (so the page can tell
// whether the address typed now is the one the token was issued for); an expired or unreadable entry is removed when read.

import { readLocal, removeLocal, STORAGE_KEYS, writeLocal } from './storage';

interface Stored {
  readonly v: 2;
  readonly emailHash: string;
  readonly token: string;
  readonly expiresAt: string;
}

const TOKEN = /^[A-Za-z0-9_-]{22}$/;
const HASH = /^[0-9a-f]{64}$/;

function parse(text: string | null): Stored | null {
  if (text === null) return null;
  try {
    const value: unknown = JSON.parse(text);
    if (typeof value !== 'object' || value === null) return null;
    const stored = value as Partial<Stored>;
    if (stored.v !== 2 || typeof stored.emailHash !== 'string' || typeof stored.token !== 'string' || typeof stored.expiresAt !== 'string') return null;
    if (!HASH.test(stored.emailHash) || !TOKEN.test(stored.token) || Number.isNaN(Date.parse(stored.expiresAt))) return null;
    return stored as Stored;
  } catch {
    return null;
  }
}

const normalize = (email: string): string => email.trim().toLowerCase();

/**
 * SHA-256 (hex) of the page, the token and the address: what is kept instead of the address (SEC-21). Null where the
 * browser has no Web Crypto (an old in-app browser, a page that is not https): then no device is kept or used, like
 * blocked storage, and the client gets a code.
 */
export async function deviceEmailHash(slug: string, token: string, email: string): Promise<string | null> {
  try {
    const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(`${slug}|${token}|${normalize(email)}`)));
    return Array.from(digest, (byte) => byte.toString(16).padStart(2, '0')).join('');
  } catch {
    return null;
  }
}

/** The entry for this page while it is valid; an unreadable or expired one is removed on the way (SEC-21). */
function liveEntry(slug: string, now: number): Stored | null {
  const key = STORAGE_KEYS.trustedDevice(slug);
  const text = readLocal(key);
  if (text === null) return null;
  const stored = parse(text);
  if (stored === null || Date.parse(stored.expiresAt) <= now) {
    removeLocal(key);
    return null;
  }
  return stored;
}

/** The token for this page when it was issued for this same address and is still valid; null otherwise. */
export async function trustedDeviceFor(slug: string, email: string, now: number = Date.now()): Promise<string | null> {
  const stored = liveEntry(slug, now);
  if (stored === null) return null;
  const hash = await deviceEmailHash(slug, stored.token, email);
  return hash !== null && stored.emailHash === hash ? stored.token : null;
}

/** The valid token kept for this page (the paused gate on Bk-1, JOURNEY-08: the server knows its address). */
export function storedDevice(slug: string, now: number = Date.now()): { token: string } | null {
  const stored = liveEntry(slug, now);
  return stored === null ? null : { token: stored.token };
}

/** Any token kept for this page (the management page offers to forget it). */
export function storedDeviceToken(slug: string): string | null {
  return parse(readLocal(STORAGE_KEYS.trustedDevice(slug)))?.token ?? null;
}

export async function rememberDevice(slug: string, email: string, token: string, expiresAt: string): Promise<void> {
  if (!TOKEN.test(token)) return;
  const emailHash = await deviceEmailHash(slug, token, email);
  if (emailHash === null) return;
  const value: Stored = { v: 2, emailHash, token, expiresAt };
  writeLocal(STORAGE_KEYS.trustedDevice(slug), JSON.stringify(value));
}

export function forgetDeviceLocally(slug: string): void {
  removeLocal(STORAGE_KEYS.trustedDevice(slug));
}
