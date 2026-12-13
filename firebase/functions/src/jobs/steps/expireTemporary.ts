import type { Deps } from '../../app/Deps.js';
import { C } from '../../lib/docs.js';
import { ts } from '../../lib/store.js';
import { sweep } from './sweep.js';

export interface TemporaryCounts {
  holds: number;
  codes: number;
  rows: number;
  waitlist: number;
  portals: number;
  /** D62-10: addresses she left, once they stop leading to her new one. */
  movedSlugs: number;
  /** WEB-05: personal links of purged bookings, once they stop leading to her page. */
  lapsedLinks: number;
  /** JOURNEY-07 (SV-03): notes of a paused client's try, 30 days after the last one. */
  attempts: number;
  /** FORMS-B: form links, seven days after they stopped taking answers (`purgeAt`). */
  formLinks: number;
  /** D280: page previews, 30 minutes after they were made. */
  previews: number;
  /** D345, D346: notes of removed devices after a year, and key requests after their 10 minutes. */
  devices: number;
}

/**
 * Everything with a short life: soft holds (5 minutes), email codes (30 minutes) and proofs, trusted devices (90 days), rate counters, idempotency keys, audit
 * events past 400 days, waitlist entries 7 days after their last day, portals revoked or idle for 180 days, a paused
 * client's try 30 days after the last one, a form link 7 days after it expired (until then the page says "expired"), a page preview after its 30 minutes (D280).
 * Each has a Firestore TTL policy too; this is the guarantee that does not depend on it.
 */
export async function expireTemporary(deps: Deps, now: number): Promise<TemporaryCounts> {
  const cutoff = ts(now);
  const expired = (collection: string, field = 'expiresAt') => deps.db.collection(collection).where(field, '<=', cutoff);
  return {
    holds: await sweep(deps, expired(C.holds)),
    codes:
      (await sweep(deps, expired(C.emailCodes))) +
      (await sweep(deps, expired(C.emailProofs))) +
      (await sweep(deps, expired(C.trustedDevices))),
    rows:
      (await sweep(deps, expired(C.rate))) +
      (await sweep(deps, expired(C.idempotency))) +
      (await sweep(deps, expired(C.audit))),
    waitlist: await sweep(deps, expired(C.waitlist)),
    // A revoked portal is removed at once, not left until its 180 days are over.
    portals: (await sweep(deps, expired(C.portal))) + (await sweep(deps, expired(C.portal, 'revokedAt'))),
    movedSlugs: await sweep(deps, expired(C.slugs)),
    lapsedLinks: await sweep(deps, expired(C.lapsedLinks)),
    attempts: await sweep(deps, expired(C.bookingAttempts)),
    formLinks: await sweep(deps, expired(C.formLinks, 'purgeAt')),
    previews: await sweep(deps, expired(C.pagePreviews)),
    devices:
      (await sweep(deps, deps.db.collectionGroup(C.removed).where('expiresAt', '<=', cutoff))) + (await sweep(deps, expired(C.keyRequests)))
  };
}
