// JOURNEY-07 (SV-03): when a client she paused tries to book, the server keeps one note of it for her app
// (BookingAttemptDoc) and pushes a generic alert at most once a day per client. The page's answer does not change:
// the client is still told that online booking is paused for her and to write to the professional.

import type { Transaction } from 'firebase-admin/firestore';

import type { Deps } from '../app/Deps.js';
import { BOOKING_ATTEMPT_DAYS, BOOKING_ATTEMPT_PUSH_HOURS } from '../config/limits.js';
import { sha256Hex } from './crypto.js';
import type { BookingAttemptDoc } from './docs.js';
import { ms, refs, ts } from './store.js';

const DAY_MS = 86_400_000;
const HOUR_MS = 3_600_000;

/** One document per client and professional: a second try updates the first. */
export function bookingAttemptId(ownerUid: string, phoneHash: string): string {
  return sha256Hex(`attempt:${ownerUid}:${phoneHash}`);
}

export interface AttemptInput {
  ownerUid: string;
  phoneHash: string;
  client: { name: string; phone: string };
  cause: BookingAttemptDoc['cause'];
  serviceName: string;
  startsAt: number;
}

/**
 * The document after one more try at `now`, and whether this try pushes (the first one, then once per
 * `BOOKING_ATTEMPT_PUSH_HOURS`). Pure: `now` is a parameter.
 */
export function nextAttempt(previous: BookingAttemptDoc | undefined, input: AttemptInput, now: number): { doc: BookingAttemptDoc; pushes: boolean } {
  const notifiedAt = previous?.notifiedAt === undefined ? undefined : ms(previous.notifiedAt);
  const pushes = notifiedAt === undefined || now - notifiedAt >= BOOKING_ATTEMPT_PUSH_HOURS * HOUR_MS;
  const doc: BookingAttemptDoc = {
    ownerUid: input.ownerUid,
    client: { name: input.client.name, phone: input.client.phone },
    phoneHash: input.phoneHash,
    cause: input.cause,
    serviceName: input.serviceName,
    startsAt: ts(input.startsAt),
    attempts: (previous?.attempts ?? 0) + 1,
    firstAt: previous?.firstAt ?? ts(now),
    lastAt: ts(now),
    ...(pushes ? { notifiedAt: ts(now) } : previous?.notifiedAt ? { notifiedAt: previous.notifiedAt } : {}),
    expiresAt: ts(now + BOOKING_ATTEMPT_DAYS * DAY_MS)
  };
  return { doc, pushes };
}

/** Writes the try inside the booking transaction (after its reads). Returns the document id and whether to push. */
export function writeAttempt(
  tx: Transaction,
  deps: Deps,
  previous: BookingAttemptDoc | undefined,
  input: AttemptInput,
  now: number
): { id: string; pushes: boolean } {
  const id = bookingAttemptId(input.ownerUid, input.phoneHash);
  const { doc, pushes } = nextAttempt(previous, input, now);
  tx.set(refs(deps.db).bookingAttempt(id), doc);
  return { id, pushes };
}

/** She started the count again, turned online booking back on, or deleted the client: the note goes. */
export async function clearAttempt(deps: Deps, ownerUid: string, phoneHash: string): Promise<void> {
  await refs(deps.db).bookingAttempt(bookingAttemptId(ownerUid, phoneHash)).delete();
}
