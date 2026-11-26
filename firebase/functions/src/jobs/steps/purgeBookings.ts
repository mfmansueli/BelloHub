import type { Deps } from '../../app/Deps.js';
import { LAPSED_LINK_DAYS } from '../../config/limits.js';
import type { BookingDoc } from '../../lib/docs.js';
import { C } from '../../lib/docs.js';
import { refs, ts } from '../../lib/store.js';
import { sweep } from './sweep.js';

const DAY_MS = 86_400_000;

/**
 * D30: bookings leave the server 7 days after the visit (`purgeAt`), and so do the requests tied to them. WEB-05: each
 * of the booking's personal links leaves a `lapsedLinks` row (her public address only) for `LAPSED_LINK_DAYS`.
 */
export async function purgeBookings(deps: Deps, now: number): Promise<{ bookings: number; requests: number }> {
  const cutoff = ts(now);
  const r = refs(deps.db);
  const bookings = await sweep(deps, deps.db.collection(C.bookings).where('purgeAt', '<=', cutoff), async (snapshot) => {
    const data = snapshot.data() as Partial<BookingDoc> | undefined;
    if (!data?.slug || !data.ownerUid || !Array.isArray(data.manageTokenHashes)) return;
    const batch = deps.db.batch();
    const lapsed = { slug: data.slug, ownerUid: data.ownerUid, expiresAt: ts(now + LAPSED_LINK_DAYS * DAY_MS) };
    for (const hash of data.manageTokenHashes) batch.set(r.lapsedLink(hash), lapsed);
    await batch.commit();
  });
  const requests = await sweep(deps, deps.db.collection(C.rescheduleRequests).where('purgeAt', '<=', cutoff));
  return { bookings, requests };
}
