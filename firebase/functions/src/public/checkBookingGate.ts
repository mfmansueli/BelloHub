import { defineUseCase } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/public.js';
import { noShowState } from '../lib/contacts.js';
import type { AvailabilityDoc, ContactDoc, TrustedDeviceDoc } from '../lib/docs.js';
import { emailHashOf } from '../lib/emailProof.js';
import { consumeRate } from '../lib/rateLimit.js';
import { isPausedFor } from '../lib/rules.js';
import { dataOf, ms, plainReader, refs } from '../lib/store.js';
import { deviceTokenHash } from '../lib/trustedDevices.js';

/**
 * JOURNEY-08 (SV-02): a returning browser learns a per-client pause before it spends the e-mail code. The answer is about
 * the client the trusted-device token was issued to (its phone hash), never about a number the caller typed, so it
 * cannot be used to test whether a phone is paused. An unknown, expired or foreign token answers `{ paused: false }`, as
 * if nothing were known: the page goes on to the usual code, and createBooking still decides (5.8). D82: the token's
 * phone is the one typed when it was issued, so the answer speaks of that client only when the token's address is one
 * proven for her (`emailHashes`); otherwise it is `{ paused: false }` too.
 */
export const checkBookingGate = defineUseCase({
  name: 'checkBookingGate',
  access: 'public',
  ...contract.checkBookingGate,
  async handle(deps, input, ctx) {
    await consumeRate(deps, 'bookingGateIp', ctx.ipHash, RATE.bookingGateIp);
    const now = deps.now();
    const r = refs(deps.db);
    const device = dataOf<TrustedDeviceDoc>(await plainReader.doc(r.trustedDevice(deviceTokenHash(input.device.token))));
    const sentEmail = input.device.email;
    if (device?.slug !== input.slug || (sentEmail !== undefined && device.emailHash !== emailHashOf(deps.pepper, sentEmail)) || ms(device.expiresAt) <= now) {
      return { paused: false };
    }
    const [availabilitySnap, contactSnap] = await Promise.all([
      r.availability(device.ownerUid).get(),
      r.contact(device.ownerUid, device.phoneHash).get()
    ]);
    const policy = dataOf<AvailabilityDoc>(availabilitySnap)?.noShow;
    const contact = dataOf<ContactDoc>(contactSnap);
    if (!(contact?.emailHashes ?? []).includes(device.emailHash)) return { paused: false };
    const stopped = contact?.onlineBookingStopped ?? false;
    const paused =
      policy !== undefined &&
      isPausedFor({
        acceptingBookings: true,
        pausedUntil: undefined,
        now,
        noShowAction: policy.isOn ? policy.action : undefined,
        noShowLimitReached: noShowState(policy, contact, now).limitReached,
        onlineBookingStopped: stopped
      });
    if (stopped) return { paused: true };
    return paused ? { paused: true, cause: 'noShows' as const } : { paused: false };
  }
});
