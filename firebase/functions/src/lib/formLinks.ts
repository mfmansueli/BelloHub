// FORMS-B (docs/plans/forms-link-contract.md): the individual form link. Pure helpers plus the one lookup by token.

import type { DocumentReference, DocumentSnapshot, Firestore } from 'firebase-admin/firestore';

import { FORM_LINK_DAYS, FORM_LINK_PURGE_DAYS } from '../config/limits.js';
import type { PublicConsentWire, PublicFormWire } from '../contracts/forms.js';
import { base64url, keyedDigest, sha256Hex } from './crypto.js';
import type { AccountDoc, FormLinkDoc, MailboxKind } from './docs.js';
import { AppError } from './errors.js';
import type { Reader } from './store.js';
import { dataOf, ms, refs, ts, txReader } from './store.js';
import { runTransaction } from './tx.js';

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

/**
 * The sealed kind of a link's one answer: her own form seals `form`, the health form `intake`, a consent
 * `consentSignature` (D188). KIND_MISMATCH otherwise.
 */
export function envelopeKindFor(kind: FormLinkDoc['kind']): MailboxKind {
  switch (kind) {
    case 'custom':
      return 'form';
    case 'health':
      return 'intake';
    case 'consent':
      return 'consentSignature';
  }
}

/** D188: the kinds sent one by one before the answer, for the photo and file requests of her own form. */
export type FormItemKind = 'formPhoto' | 'formFile';

export function isFormItemKind(kind: MailboxKind): kind is FormItemKind {
  return kind === 'formPhoto' || kind === 'formFile';
}

/**
 * SEC-09 (D188): what a link does with a photo or file envelope, decided on the link as it is now. `same`: this exact
 * envelope was taken already (a retry; also after the app collected it). `open`: a new item, and a slot of its kind
 * is free. Anything else is refused: KIND_MISMATCH when the link's form asks for no item of that kind, ALREADY_ANSWERED
 * once the answer is in (the answer comes last and lists the items), RATE_LIMITED when every slot of that kind is
 * taken. Pure.
 */
export function itemDecision(
  link: Pick<FormLinkDoc, 'kind' | 'photoSlots' | 'fileSlots' | 'items' | 'answeredAt'>,
  kind: FormItemKind,
  itemId: string,
  ctHash: string
): { outcome: 'same' | 'open' } | { outcome: 'refused'; code: 'KIND_MISMATCH' | 'ALREADY_ANSWERED' | 'RATE_LIMITED'; maxItems?: number } {
  const slots = link.kind !== 'custom' ? 0 : kind === 'formPhoto' ? (link.photoSlots ?? 0) : (link.fileSlots ?? 0);
  if (slots === 0) return { outcome: 'refused', code: 'KIND_MISMATCH' };
  const taken = link.items ?? {};
  const known = taken[itemId];
  if (known) return known.kind === kind && known.ctHash === ctHash ? { outcome: 'same' } : { outcome: 'refused', code: 'ALREADY_ANSWERED' };
  if (link.answeredAt !== undefined) return { outcome: 'refused', code: 'ALREADY_ANSWERED' };
  const used = Object.values(taken).filter((item) => item.kind === kind).length;
  if (used >= slots) return { outcome: 'refused', code: 'RATE_LIMITED', maxItems: slots };
  return { outcome: 'open' };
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
export function isSameFormLink(
  existing: Pick<FormLinkDoc, 'ownerUid' | 'kind' | 'form' | 'consent'>,
  ownerUid: string,
  form: PublicFormWire | undefined,
  consent?: PublicConsentWire
): boolean {
  if (existing.ownerUid !== ownerUid) return false;
  if (consent !== undefined) return existing.kind === 'consent' && canonicalJson(existing.consent) === canonicalJson(consent);
  if (form === undefined) return existing.kind === 'health';
  return existing.kind === 'custom' && canonicalJson(existing.form) === canonicalJson(form);
}

/**
 * The form link a token opens: its hash is looked up, the token itself is never stored. Unknown and purged links are
 * NOT_FOUND; one she cancelled is LINK_CANCELLED (W8c), and one past `expiresAt` is LINK_EXPIRED, so the page can say
 * which. Cancelled wins over expired: it is what she did. P6 (W8a): both carry `details.slug`, her public address
 * (like an expired booking link's TOKEN_EXPIRED, WEB-05), looked up now and never stored on the link, so the page can
 * name her and offer "Ask on WhatsApp"; never anything about the client.
 */
export async function findFormLinkByToken(reader: Reader, db: Firestore, token: string, now: number): Promise<TokenFormLink> {
  const result = await reader.query(refs(db).formLinks().where('tokenHash', '==', formLinkTokenHash(token)).limit(1));
  const snapshot = result.docs[0];
  if (!snapshot) throw new AppError('NOT_FOUND');
  const data = snapshot.data() as FormLinkDoc;
  if (now >= ms(data.purgeAt)) throw new AppError('NOT_FOUND');
  const ended = data.cancelledAt !== undefined ? 'LINK_CANCELLED' : now >= ms(data.expiresAt) ? 'LINK_EXPIRED' : null;
  if (ended) {
    const slug = dataOf<AccountDoc>(await reader.doc(refs(db).account(data.ownerUid)))?.slug;
    throw new AppError(ended, slug ? { slug } : undefined);
  }
  return { id: snapshot.id, ref: snapshot.ref, data };
}

/**
 * P6 (D230): whether opening the link now is its first opening worth keeping: nobody opened it before and it is not
 * answered yet (an answered link has nothing left to remind about). Pure.
 */
export function isFirstOpening(link: Pick<FormLinkDoc, 'openedAt' | 'answeredAt'>): boolean {
  return link.openedAt === undefined && link.answeredAt === undefined;
}

/**
 * P6 (D230): records the first time the client opened the link, a timestamp and nothing else. In a transaction, so two
 * pages opening at once keep the earlier time. Best effort: the page opens even when this write fails.
 */
export async function recordOpening(db: Firestore, ref: DocumentReference, now: number): Promise<boolean> {
  return runTransaction(db, async (tx) => {
    const current = dataOf<FormLinkDoc>(await txReader(tx).doc(ref));
    if (!current || !isFirstOpening(current)) return false;
    tx.update(ref, { openedAt: ts(now) });
    return true;
  });
}

/**
 * P6 (D230): of the links she asked about, the ones that are hers and were opened, with when. A link of another
 * professional, a cancelled or purged one, and one nobody opened are left out alike, so ids are never probed. Pure.
 */
export function openedLinks(
  snapshots: readonly Pick<DocumentSnapshot, 'id' | 'exists' | 'data'>[],
  ownerUid: string,
  now: number
): { linkId: string; openedAt: number }[] {
  const opened: { linkId: string; openedAt: number }[] = [];
  for (const snapshot of snapshots) {
    if (!snapshot.exists) continue;
    const link = snapshot.data() as FormLinkDoc;
    if (link.ownerUid !== ownerUid || link.openedAt === undefined || link.cancelledAt !== undefined || now >= ms(link.purgeAt)) continue;
    opened.push({ linkId: snapshot.id, openedAt: ms(link.openedAt) });
  }
  return opened;
}
