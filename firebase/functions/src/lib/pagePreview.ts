// D280 (BB11, BB12): her page preview. The app asks `createPagePreview` for a short-lived token for her draft page; the
// web opens it at `<web>/v/<token>` and renders the real booking page from it, marked as a preview, never bookable.

import type { Firestore } from 'firebase-admin/firestore';

import type { AccountDoc, PagePreviewDoc } from './docs.js';
import type { Calendar } from './calendar.js';
import { sha256Hex } from './crypto.js';
import { AppError } from './errors.js';
import { dataOf, ms, refs } from './store.js';

/** How long a preview token opens her draft: one look at her page, not a second address for it. */
export const PREVIEW_TTL_MS = 30 * 60_000;

/** What `pagePreviews.tokenHash` holds. Domain-separated from every other token hash. */
export function previewTokenHash(token: string): string {
  return sha256Hex(`pagePreview:${token}`);
}

export interface OpenPreview {
  readonly doc: PagePreviewDoc;
  readonly account: AccountDoc;
}

/**
 * The preview a token opens. Unknown, replaced by a newer preview, expired, or of an account that no longer exists:
 * all `NOT_FOUND`, so a token says nothing about why it stopped working.
 */
export async function findPreviewByToken(db: Firestore, token: string, now: number): Promise<OpenPreview> {
  const r = refs(db);
  const found = await r.pagePreviews().where('tokenHash', '==', previewTokenHash(token)).limit(1).get();
  const doc = found.docs[0] === undefined ? undefined : dataOf<PagePreviewDoc>(found.docs[0]);
  if (!doc || ms(doc.expiresAt) <= now) throw new AppError('NOT_FOUND');
  const account = dataOf<AccountDoc>(await r.account(doc.ownerUid).get());
  if (!account) throw new AppError('NOT_FOUND');
  return { doc, account };
}

/** Her draft as the slot functions read a published page: her real bookings and holds still occupy their times. */
export function previewCalendar(preview: OpenPreview): Calendar {
  return {
    ownerUid: preview.doc.ownerUid,
    slug: preview.doc.profile.slug,
    profile: preview.doc.profile,
    availability: preview.doc.availability,
    account: preview.account
  };
}
