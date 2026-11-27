import type { Deps } from '../app/Deps.js';
import type { BookingDoc } from '../lib/docs.js';
import { isToday } from '../lib/notificationPrefs.js';
import { freedTimeOf, waitlistMatchesFor } from '../lib/waitlistMatch.js';
import { notifyOwner } from '../push/notifyOwner.js';
import type { PushMessage } from '../push/PushSender.js';

type ClientAction = NonNullable<BookingDoc['lastClientAction']>['kind'];

/**
 * What each client action pushes. A move and a cancellation are `booking` pushes (the tap opens the booking) whose
 * event makes the alert say what happened; before events they all read "new booking".
 */
const MESSAGE_OF_ACTION: Record<ClientAction, Pick<PushMessage, 'kind' | 'event'>> = {
  rescheduled: { kind: 'booking', event: 'moved' },
  confirmed: { kind: 'bookingConfirmed' },
  late: { kind: 'bookingLate' },
  cancelled: { kind: 'booking', event: 'cancelled' }
};

/**
 * Pushes a generic message to the professional's devices when the CLIENT did something (docs/11 section 3): a new
 * booking or request, a change, a cancellation, a confirmation, a late arrival. The payload is a kind, the booking id
 * and, for a booking, the event (new, request, moved, cancelled), never a name. A new booking that waits for her
 * approval (`pendingApproval`, also the unverified WhatsApp requests of D58) is a `request`, anything else `new`. What she does herself (approve, cancel, move) is not echoed back to her. A cancellation, and a
 * move that left its time (JOURNEY-19), also check the waitlist and push `waitlist` when somebody could take the freed
 * time.
 */
export async function handleBookingWritten(
  deps: Deps,
  bookingId: string,
  before: BookingDoc | undefined,
  after: BookingDoc | undefined
): Promise<void> {
  if (!after) return;
  const now = deps.now();
  // SET-02: a push about a visit today always rings (before or after a move, in the visit's time zone).
  const today = [after, before].some((doc) => doc !== undefined && isToday(doc.startsAt.toMillis(), after.timeZoneID, now));
  if (!before) {
    // A visit she added by hand in the app (`registerManualBooking`) is her own doing: never echoed back to her.
    if (after.origin === 'manual') return;
    const event = after.status === 'pendingApproval' ? 'request' : 'new';
    await notifyOwner(deps, after.ownerUid, { kind: 'booking', id: bookingId, event }, { today });
    return;
  }
  const action = after.lastClientAction;
  const previous = before.lastClientAction;
  const unchanged = previous?.kind === action?.kind && previous?.at.toMillis() === action?.at.toMillis();
  if (!action || unchanged) return;

  await notifyOwner(deps, after.ownerUid, { ...MESSAGE_OF_ACTION[action.kind], id: bookingId }, { today });
  const freed = freedTimeOf(action.kind, before, after);
  if (freed) {
    const matches = await waitlistMatchesFor(deps, freed);
    const first = matches[0];
    if (first) await notifyOwner(deps, after.ownerUid, { kind: 'waitlist', id: first.id });
  }
}
