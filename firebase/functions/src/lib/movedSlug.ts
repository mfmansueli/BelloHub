// D62-10: an address she left keeps leading to her new one for MOVED_SLUG_DAYS (claimSlug). getPublicPage already
// follows it; this makes every other public call follow it too (flow-web.md section 8: getSlots, holdSlot,
// createBooking, ... on a left address answered NOT_FOUND), so a page left open on the old address, an old e-mail or a
// stale link keeps working.

import type { Firestore } from 'firebase-admin/firestore';

import type { PublicProfileDoc, SlugDoc } from './docs.js';
import type { Reader } from './store.js';
import { dataOf, msOpt, refs } from './store.js';

/** Pure: the address a claim leads to at `now` (its move while it lasts), or the address itself. */
export function liveAddress(slug: string, claim: Pick<SlugDoc, 'movedTo' | 'expiresAt'> | undefined, now: number): string {
  if (claim?.movedTo === undefined) return slug;
  const expiresAt = msOpt(claim.expiresAt);
  return expiresAt !== undefined && now < expiresAt ? claim.movedTo : slug;
}

/** The input with `slug` replaced by the address it leads to now; any other input is returned as it is. */
export async function withLiveSlug(db: Firestore, input: unknown, now: number): Promise<unknown> {
  if (typeof input !== 'object' || input === null || !('slug' in input) || typeof input.slug !== 'string') return input;
  const claim = dataOf<SlugDoc>(await refs(db).slug(input.slug).get());
  const live = liveAddress(input.slug, claim, now);
  return live === input.slug ? input : { ...input, slug: live };
}

/**
 * Her public profile for an address a booking was made under. A booking keeps the address of the day it was made, so
 * after she moved (claimSlug deletes the old page) the client's page, her calendar file, the e-mails and her own calls
 * on that booking read the page the address now leads to. The claim keeps her uid, so this never reaches another
 * professional's page.
 */
export async function profileFor(reader: Reader, db: Firestore, slug: string): Promise<PublicProfileDoc | undefined> {
  const r = refs(db);
  const profile = dataOf<PublicProfileDoc>(await reader.doc(r.profile(slug)));
  if (profile) return profile;
  const movedTo = dataOf<SlugDoc>(await reader.doc(r.slug(slug)))?.movedTo;
  return movedTo === undefined ? undefined : dataOf<PublicProfileDoc>(await reader.doc(r.profile(movedTo)));
}
