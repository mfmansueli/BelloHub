// W0 web leftover (master plan, "rebook chunk + data in parallel"): Book again lives in the token-pages chunk, and
// its data (the booking or the portal, then her page) used to start only once that chunk had arrived: two waits in a
// row on a slow phone. The route starts the data here, in the main bundle, at the same moment as the chunk; the page
// takes what was started. Nothing is kept: the page takes it once, and a retry or a later visit fetches anew.

import { api } from '../api/client';
import { ApiError } from '../api/errors';
import type { BookingView, PortalView, PublicProfile } from '../api/types';
import { loadPublicPage } from './pageData';

export type RebookSource =
  | { readonly kind: 'portal'; readonly portal: PortalView & { readonly rebook: NonNullable<PortalView['rebook']> }; readonly profile: PublicProfile }
  | { readonly kind: 'manage'; readonly booking: BookingView; readonly profile: PublicProfile };

const started = new Map<string, Promise<RebookSource>>();
const taken = new Set<string>();

async function fetchSource(token: string, kind: 'manage' | 'portal'): Promise<RebookSource> {
  if (kind === 'portal') {
    const portal = await api.getPortal(token);
    const rebook = portal.rebook;
    if (rebook === undefined) throw new ApiError('notFound');
    return { kind, portal: { ...portal, rebook }, profile: await loadPublicPage(portal.slug) };
  }
  const booking = await api.getBooking(token);
  return { kind, booking, profile: await loadPublicPage(booking.professional.slug) };
}

/** Starts the data of Book again beside its chunk (App.tsx). Repeated renders start it once. */
export function prefetchRebook(token: string, kind: 'manage' | 'portal'): void {
  const key = `${kind}:${token}`;
  if (started.has(key) || taken.has(key)) return;
  const pending = fetchSource(token, kind);
  // A failure is the page's to show when it takes the promise; until then it must not be an unhandled rejection.
  pending.catch(() => undefined);
  started.set(key, pending);
}

/** The data of Book again: what the route started, taken once; otherwise (a retry) a new fetch. */
export function takeRebookSource(token: string, kind: 'manage' | 'portal'): Promise<RebookSource> {
  const key = `${kind}:${token}`;
  const pending = started.get(key);
  started.delete(key);
  taken.add(key);
  return pending ?? fetchSource(token, kind);
}
