// FORMS-B (docs/plans/forms-link-contract.md): the individual form link. Pure helpers plus the one lookup by token.

import type { DocumentReference, Firestore } from 'firebase-admin/firestore';

import { FORM_LINK_DAYS, FORM_LINK_PURGE_DAYS } from '../config/limits.js';
import type { PublicFormWire } from '../contracts/forms.js';
import { base64url, keyedDigest, sha256Hex } from './crypto.js';
import type { FormLinkDoc, MailboxKind } from './docs.js';
import { AppError } from './errors.js';
import type { Reader } from './store.js';
import { ms, refs } from './store.js';

const DAY_MS = 86_400_000;

export interface TokenFormLink {
  id: string;
  ref: DocumentReference;
  data: FormLinkDoc;
}

/**
 * The token of a form link: 128 bits derived from the pepper and the app's `linkId`, in the same 22-character form as
 * every token. Derived rather than random so "share again" asks the server for the same URL instead of the app (or
 * the server) keeping it; only its hash is stored. Unguessable without the pepper (Secret Manager, never rotated).
 */
export function formLinkToken(pepper: string, linkId: string): string {
  return base64url(keyedDigest(pepper, 'formLink', linkId).subarray(0, 16));
}

/** What `formLinks.tokenHash` holds. Domain-separated from the manage-token hash, so the two can never be mixed up. */
export function formLinkTokenHash(token: string): string {
  return sha256Hex(`formLink:${token}`);
}

/** A link stops taking answers `FORM_LINK_DAYS` after it was made and is purged `FORM_LINK_PURGE_DAYS` later. */
export function formLinkTimes(createdAt: number): { expiresAt: number; purgeAt: number } {
  const expiresAt = createdAt + FORM_LINK_DAYS * DAY_MS;
  return { expiresAt, purgeAt: expiresAt + FORM_LINK_PURGE_DAYS * DAY_MS };
}

/** The sealed kind a link takes: her own form seals `form`, the health form seals `intake` (KIND_MISMATCH otherwise). */
export function envelopeKindFor(kind: FormLinkDoc['kind']): MailboxKind {
  return kind === 'custom' ? 'form' : 'intake';
}

/**
 * JSON with object keys sorted: Firestore does not keep the order of map keys, so two equal forms are compared by
 * content. Array order is content (the order of questions and options).
 */
export function canonicalJson(value: unknown): string {
  if (Array.isArray(value)) return `[${value.map(canonicalJson).join(',')}]`;
  if (value !== null && typeof value === 'object') {
    const entries = Object.entries(value as Record<string, unknown>)
      .filter(([, item]) => item !== undefined)
      .sort(([left], [right]) => (left < right ? -1 : left > right ? 1 : 0));
    return `{${entries.map(([key, item]) => `${JSON.stringify(key)}:${canonicalJson(item)}`).join(',')}}`;
  }
  return JSON.stringify(value);
}

/**
 * Whether a second `createFormLink` under an existing id asks for the same link: same owner, same kind and, for her
 * own form, the same published version word for word. Anything else is CONFLICT (the app never reuses an id).
 */
export function isSameFormLink(existing: Pick<FormLinkDoc, 'ownerUid' | 'kind' | 'form'>, ownerUid: string, form: PublicFormWire | undefined): boolean {
  if (existing.ownerUid !== ownerUid) return false;
  if (form === undefined) return existing.kind === 'health';
  return existing.kind === 'custom' && canonicalJson(existing.form) === canonicalJson(form);
}

/**
 * The form link a token opens: its hash is looked up, the token itself is never stored. Unknown, cancelled (deleted)
 * and purged links are NOT_FOUND; a link past `expiresAt` but not yet purged is LINK_EXPIRED, so the page can say so.
 */
export async function findFormLinkByToken(reader: Reader, db: Firestore, token: string, now: number): Promise<TokenFormLink> {
  const result = await reader.query(refs(db).formLinks().where('tokenHash', '==', formLinkTokenHash(token)).limit(1));
  const snapshot = result.docs[0];
  if (!snapshot) throw new AppError('NOT_FOUND');
  const data = snapshot.data() as FormLinkDoc;
  if (now >= ms(data.purgeAt)) throw new AppError('NOT_FOUND');
  if (now >= ms(data.expiresAt)) throw new AppError('LINK_EXPIRED');
  return { id: snapshot.id, ref: snapshot.ref, data };
}
