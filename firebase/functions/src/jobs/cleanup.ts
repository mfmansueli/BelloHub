import type { Deps } from '../app/Deps.js';
import { expireEnvelopes } from './steps/expireEnvelopes.js';
import { expireRequests } from './steps/expireRequests.js';
import { expireTemporary } from './steps/expireTemporary.js';
import { finishDeletions } from './steps/finishDeletions.js';
import { pruneKeyrings } from './steps/pruneKeyrings.js';
import { purgeBookings } from './steps/purgeBookings.js';
import { reconcileBlobs } from './steps/reconcileBlobs.js';

export interface CleanupReport {
  bookings: number;
  requests: number;
  /** Booking requests released unanswered: unverified after 24 hours, verified after 48 (CROSS-SYSTEM-12). */
  expiredRequests: number;
  envelopes: number;
  holds: number;
  /** JOURNEY-07 (SV-03): notes of a paused client's try, 30 days after the last one. */
  attempts: number;
  codes: number;
  rows: number;
  waitlist: number;
  portals: number;
  /** D62-10: addresses she left, released after a year. */
  movedSlugs: number;
  /** WEB-05: personal links of purged bookings, released after LAPSED_LINK_DAYS. */
  lapsedLinks: number;
  /** FORMS-B: form links past `purgeAt` (expiry + 7 days). */
  formLinks: number;
  /** D280: page previews past their 30 minutes. */
  previews: number;
  /** D345, D346: removed devices' notes after a year, key requests after 10 minutes. */
  devices: number;
  blobs: number;
  accounts: number;
  /** Key rings that lost retired keys nobody can need any more (D51). */
  keyrings: number;
}

/**
 * The retention jobs (D30, docs/11 section 3), one pass. `now` is a parameter so tests can run it at any instant with
 * a fixed clock; the scheduled function passes the real time. Every step is idempotent and bounded.
 */
export async function runCleanup(deps: Deps, now: number = deps.now()): Promise<CleanupReport> {
  const expiredRequests = await expireRequests(deps, now);
  const { bookings, requests } = await purgeBookings(deps, now);
  const envelopes = await expireEnvelopes(deps, now);
  const temporary = await expireTemporary(deps, now);
  const blobs = await reconcileBlobs(deps);
  const accounts = await finishDeletions(deps);
  const keyrings = await pruneKeyrings(deps, now);
  const report: CleanupReport = { bookings, requests, expiredRequests, envelopes, ...temporary, blobs, accounts, keyrings };
  deps.log.info('cleanup.done', {
    job: 'cleanup',
    bookings,
    requests,
    expired: expiredRequests,
    envelopes,
    holds: temporary.holds,
    codes: temporary.codes,
    rows: temporary.rows,
    waitlist: temporary.waitlist,
    portals: temporary.portals,
    movedSlugs: temporary.movedSlugs,
    lapsedLinks: temporary.lapsedLinks,
    attempts: temporary.attempts,
    formLinks: temporary.formLinks,
    previews: temporary.previews,
    devices: temporary.devices
  });
  return report;
}
