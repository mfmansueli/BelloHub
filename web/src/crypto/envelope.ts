// The sealed envelope, exactly as docs/06-PRIVACY-SECURITY.md section 3 specifies. This file is pure (no HPKE,
// no network) so the rules that bind a ciphertext to its kind, item and key are easy to read and to test.
//
//   suite  HPKE (RFC 9180) base mode, DHKEM(X25519, HKDF-SHA256) 0x0020, HKDF-SHA256 0x0001, ChaCha20-Poly1305 0x0003
//   info   UTF-8 "bellohub/inbox/v1"
//   aad    UTF-8 "bellohub/v1|<kind>|<itemId>|<keyId>"
//   keyId  base64url(SHA-256(pub)[0..<8])

import type { AddressPayload } from '../app/booking/homeAddress';
import type { InboxKey } from '../api/types';
import { decodeBase64Url, encodeBase64Url } from '../lib/base64url';

export const SUITE_NAME = 'hpke-x25519-hkdf-sha256-chacha20poly1305' as const;
export const ENVELOPE_VERSION = 1 as const;
export const INFO_TEXT = 'bellohub/inbox/v1';

export type PayloadKind = 'intake' | 'checkin' | 'datarequest' | 'form' | 'avatar' | 'formPhoto' | 'formFile' | 'consentSignature' | 'address';

/** Largest plaintext per kind, after padding (docs/06 section 3.4). */
export const PAYLOAD_LIMITS: Readonly<Record<PayloadKind, number>> = {
  intake: 256 * 1024,
  checkin: 3 * 1024 * 1024,
  datarequest: 8 * 1024,
  // D236: the address of a home visit, a few short lines: the server's `addressBytes` (4 KiB).
  address: 4 * 1024,
  // Her own form (FORMS-B): up to 150 questions and, since the form import (C5), one or two signature drawings: the
  // server's `formBytes` (192 KiB). The words alone stay within `textLimit`'s 48 KiB.
  form: 192 * 1024,
  // D177: her photo of herself, a 400 px JPEG of at most 120 KB as base64 in 16 KiB blocks: under 200 KB sealed, so
  // the server keeps it in Firestore.
  avatar: 192 * 1024,
  // D188: one photo of a photo request, at most 2048 px and 3 MiB as a JPEG, as base64 in 16 KiB blocks (Storage).
  formPhoto: 4 * 1024 * 1024 + 64 * 1024,
  // D188: one file of a file request, a PDF or a photo of at most 10 MiB, as base64 in 16 KiB blocks (Storage).
  formFile: 14 * 1024 * 1024,
  // D191: a consent signature: the drawing (at most 64 KiB) and a selfie (at most 400 KiB) as base64, 16 KiB blocks.
  consentSignature: 640 * 1024,
};

export class SealError extends Error {
  constructor(readonly reason: 'keyMismatch' | 'tooLarge' | 'unsupported') {
    super(reason);
    this.name = 'SealError';
  }
}

const encoder = new TextEncoder();

export function utf8(text: string): Uint8Array {
  return encoder.encode(text);
}

export function aadText(kind: PayloadKind, itemId: string, keyId: string): string {
  return `bellohub/v1|${kind}|${itemId}|${keyId}`;
}

/** `keyId = base64url(SHA-256(pub)[0..<8])`. */
export async function keyIdOf(publicKey: Uint8Array): Promise<string> {
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', new Uint8Array(publicKey)));
  return encodeBase64Url(digest.slice(0, 8));
}

/**
 * The page seals only to a key that is what it claims to be: an X25519 key of 32 bytes whose key id is the hash
 * of the key itself. A server that swaps the key and forgets to recompute the id is caught here (the stronger
 * check, against the key the professional's phone derived, is the app's, docs/06 section 3.2).
 */
export async function verifiedPublicKey(key: InboxKey): Promise<Uint8Array> {
  // The type says 'hpke-v1', the server's JSON may say anything.
  if ((key.alg as string) !== 'hpke-v1') throw new SealError('unsupported');
  let pub: Uint8Array;
  try {
    pub = decodeBase64Url(key.pub);
  } catch {
    throw new SealError('keyMismatch');
  }
  if (pub.length !== 32 || encodeBase64Url(pub) !== key.pub) throw new SealError('keyMismatch');
  if ((await keyIdOf(pub)) !== key.keyId) throw new SealError('keyMismatch');
  return pub;
}

/**
 * The padding block: 1 KiB, or 16 KiB for a check-in that carries a photo and for a client's photo (`avatar`, which
 * always carries one), to blur sizes (docs/06 section 3.1).
 */
export function paddingUnit(kind: PayloadKind, hasPhoto: boolean): number {
  const carriesPicture = kind === 'avatar' || kind === 'formPhoto' || kind === 'formFile' || kind === 'consentSignature';
  return carriesPicture || (kind === 'checkin' && hasPhoto) ? 16 * 1024 : 1024;
}

/**
 * Serializes `payload` with a trailing `_pad` string so the UTF-8 length is a multiple of `unit`.
 * Padding characters are ASCII, so one character is one byte.
 */
export function padPayload(payload: object, unit: number): Uint8Array {
  const base = JSON.stringify({ ...payload, _pad: '' });
  const length = utf8(base).length;
  const fill = (unit - (length % unit)) % unit;
  return utf8(JSON.stringify({ ...payload, _pad: '0'.repeat(fill) }));
}

/** A fresh random UUID v4 for the item id (single-use, generated in the browser). */
export function newItemId(): string {
  if (typeof crypto.randomUUID === 'function') return crypto.randomUUID();
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  bytes[6] = ((bytes[6] ?? 0) & 0x0f) | 0x40;
  bytes[8] = ((bytes[8] ?? 0) & 0x3f) | 0x80;
  const hex = Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('');
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`;
}

// MARK: - Payloads (docs/06 section 3.4)

export type AnswerValue = boolean | string | readonly string[];

/**
 * Schema 2 (D55): the answers only. Schema 1 also carried `clientName`, `guardianName`, a `consent` block and an
 * optional `signaturePng`; consents are the professional's own business now, so the page collects no signature and
 * the booking id is what ties the answers to the client.
 */
export interface IntakePayload {
  readonly schema: 2;
  /** Empty when the form came through a form link (FORMS-B): no visit is behind it, `linkId` is. */
  readonly bookingId: string;
  /** The form link the answers came through; her app files them under the client it made the link for. */
  readonly linkId?: string;
  readonly localeId: string;
  readonly formVersion: string;
  readonly answers: Readonly<Record<string, AnswerValue>>;
  /** What she wrote under a yes whose question asks for details (12.2, D198), by question key; absent when none. */
  readonly details?: Readonly<Record<string, string>>;
  readonly isForMinor: boolean;
  /** The name of the person under 18 the visit is for (a question of the form, not a signature). */
  readonly minorName?: string;
  readonly submittedAt: string;
}

export type Feeling = 'good' | 'okay' | 'irritated' | 'reaction';

export interface CheckinPayload {
  readonly schema: 1;
  readonly bookingId: string;
  readonly feeling: Feeling;
  readonly note?: string;
  /** JPEG as base64, at most 1.5 MB, EXIF stripped by the canvas re-encode. */
  readonly photoJpeg?: string;
  readonly submittedAt: string;
}

export interface DataRequestPayload {
  readonly schema: 1;
  readonly request: 'copy' | 'delete';
  readonly name: string;
  readonly phone: string;
  readonly note?: string;
  readonly submittedAt: string;
}

/**
 * A signature step of her form (form import fidelity, C5): the name she typed, her drawing (or her typed name) as a
 * PNG in base64, and the SHA-256 of the exact words she signed, as 64 lowercase hex digits (Swift
 * `FormSignatureAnswer`, `ConsentTextHash`).
 */
export interface FormSignatureValue {
  readonly name: string;
  readonly png: string;
  readonly textHash: string;
}

/** One answer to her own form: the words, the chosen option ids (one for single and yes/no), a number, or a signature. */
export type FormAnswerValue =
  | { readonly text: string }
  | { readonly choices: readonly string[] }
  | { readonly number: number }
  | { readonly signature: FormSignatureValue };

export interface FormAnswer {
  readonly questionID: string;
  readonly value: FormAnswerValue;
  /** The few words she added after a choice that asks for details; absent when none. */
  readonly details?: string;
}

/**
 * Kind `form` (forms-link-contract.md section 5): the answers to one version of her own form, through one form link.
 * A question left blank has no entry. No points, values or results: the page has none and computes none.
 */
export interface FormAnswersPayload {
  readonly schema: 1;
  readonly linkId: string;
  readonly formID: string;
  readonly version: number;
  readonly localeId: string;
  readonly answers: readonly FormAnswer[];
  /**
   * D188: the photos and files sent before this answer, each in its own envelope (`formPhoto` / `formFile`), so the
   * app knows what to wait for. Absent when the form asks for none.
   */
  readonly items?: readonly FormItemRef[];
  /** D188 (C3): the client ticked the authorization box: which version of its words, and when. */
  readonly authorization?: { readonly textVersion: string; readonly agreedAt: string };
  readonly submittedAt: string;
}

/** One photo or file sent for this answer: its envelope's item id and the request it answers. */
export interface FormItemRef {
  readonly itemId: string;
  readonly questionID: string;
  readonly kind: 'photo' | 'file';
}

/**
 * Kinds `formPhoto` and `formFile` (D188, C4): one photo (a JPEG the page made, no location) or one file (a PDF or a
 * photo as chosen) for one request; `index` is its place in the request (0, 1, …).
 */
export interface FormItemPayload {
  readonly schema: 1;
  readonly linkId: string;
  readonly questionID: string;
  readonly index: number;
  /** Photos only: the request's purpose. */
  readonly purpose?: 'before' | 'progress' | 'after';
  /** Files only: the name on the client's phone. */
  readonly fileName?: string;
  /** "image/jpeg" for a photo; "application/pdf", "image/jpeg", "image/png" or "image/heic" for a file. */
  readonly contentType: string;
  /** The bytes as base64 (standard alphabet, no `data:` prefix). */
  readonly data: string;
  readonly submittedAt: string;
}

/**
 * Kind `consentSignature` (D188 G4, D191): she read the consent (`version`, `textHash` of the words shown), agreed,
 * typed her full name (a guardian's for a minor) and drew her signature; a selfie when the consent asks for one.
 */
/** D227: one page she initialled: its place in the document and when (ISO). */
export interface ConsentInitial {
  readonly page: number;
  readonly at: string;
}

export interface ConsentSignaturePayload {
  readonly schema: 1;
  /** The consent link it was signed on: a consent never travels through a booking (D235). */
  readonly linkId: string;
  readonly consentID: string;
  readonly version: number;
  readonly textHash: string;
  readonly localeId: string;
  readonly signedName: string;
  readonly guardian?: { readonly name: string; readonly relation: 'mother' | 'father' | 'otherGuardian' };
  /** The drawing as a PNG, base64. */
  readonly signaturePng: string;
  /** The front-camera photo as a JPEG, base64 (no location). */
  readonly selfieJpeg?: string;
  /** D227: when she initialled each page of the document (page 0 first), when the consent asks for initials. */
  readonly initials?: readonly ConsentInitial[];
  /** D227: the separate image-use tick, only when the consent has one: true = she allowed it, false = she did not. */
  readonly imageUse?: boolean;
  readonly agreedAt: string;
  readonly submittedAt: string;
}

/**
 * Kind `avatar` (D177): a photo of herself she chose to send after booking, so the professional knows her face. A
 * 400 by 400 px JPEG re-encoded in a canvas (no EXIF, no location), at most 120 KB.
 */
export interface AvatarPayload {
  readonly schema: 1;
  readonly bookingId: string;
  /** The JPEG as base64 (standard alphabet, no `data:` prefix). */
  readonly photoJpeg: string;
  readonly submittedAt: string;
}

export type SealablePayload =
  | { readonly kind: 'intake'; readonly payload: IntakePayload }
  | { readonly kind: 'checkin'; readonly payload: CheckinPayload }
  | { readonly kind: 'datarequest'; readonly payload: DataRequestPayload }
  | { readonly kind: 'form'; readonly payload: FormAnswersPayload }
  | { readonly kind: 'avatar'; readonly payload: AvatarPayload }
  | { readonly kind: 'formPhoto'; readonly payload: FormItemPayload }
  | { readonly kind: 'formFile'; readonly payload: FormItemPayload }
  | { readonly kind: 'consentSignature'; readonly payload: ConsentSignaturePayload }
  | { readonly kind: 'address'; readonly payload: AddressPayload };
