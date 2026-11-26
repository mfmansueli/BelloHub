// JOURNEY-08: a client paused at this professional (the no-show limit, or booking she stopped by hand) learns it on
// Bk-1, before choosing a time and spending the e-mail code. Only a browser that already verified an address on this
// page asks (its trusted-device token, API.md 5.19), and the server answers about that token's own client, never about
// a typed phone. Anything else (no token, an error, a page paused for everyone) leaves the page as it is: createBooking
// still decides.

import { useEffect, useState } from 'preact/hooks';

import { api } from '../../api/client';
import type { BookingGate, PublicProfile } from '../../api/types';
import { storedDevice } from '../../lib/trustedDevice';

/** The gate when online booking is paused for this browser's client; null while unknown or open. */
export function useBookingGate(profile: PublicProfile): BookingGate | null {
  const [gate, setGate] = useState<BookingGate | null>(null);
  const accepting = profile.booking.acceptingBookings;
  useEffect(() => {
    const device = accepting ? storedDevice(profile.slug) : null;
    if (device === null) return undefined;
    let live = true;
    api.checkBookingGate(profile.slug, device).then(
      (answer) => {
        if (live) setGate(answer);
      },
      () => undefined,
    );
    return () => {
      live = false;
    };
  }, [profile.slug, accepting]);
  return gate?.paused === true ? gate : null;
}
