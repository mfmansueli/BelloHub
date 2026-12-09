// D227, D229: the pages of her consent documents in Cloud Storage. Pure helpers; the functions do the IO.

import { CONSENT } from '../config/limits.js';
import { sha256HexBytes } from './crypto.js';

/**
 * Where one page lives: under her uid, named by the SHA-256 of its JPEG, so the same page is stored once whatever the
 * number of consents, versions and links that show it, and a page can never be swapped under a published hash.
 */
export function consentPagePath(ownerUid: string, sha256: string): string {
  return `consentPages/${ownerUid}/${sha256}.jpg`;
}

/** Everything of hers under this prefix goes with her account. */
export function consentPagesPrefix(ownerUid: string): string {
  return `consentPages/${ownerUid}/`;
}

/** A JPEG starts with FF D8 FF: a page is a picture the page can show, never another kind of file. */
export function isJpeg(bytes: Buffer): boolean {
  return bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff;
}

/**
 * Why a page she sends cannot be kept, or null when it can: within `CONSENT.pageBytes`, a JPEG, and the very bytes
 * its hash names (the hash is what the published consent and the client's signature quote).
 */
export function pageProblem(bytes: Buffer, sha256: string): 'tooLarge' | 'notJpeg' | 'hashMismatch' | null {
  if (bytes.length === 0 || bytes.length > CONSENT.pageBytes) return 'tooLarge';
  if (!isJpeg(bytes)) return 'notJpeg';
  return sha256HexBytes(bytes) === sha256 ? null : 'hashMismatch';
}
