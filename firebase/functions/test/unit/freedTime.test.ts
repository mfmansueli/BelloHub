import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import type { BookingDoc } from '../../src/lib/docs.js';
import { freedTimeOf } from '../../src/lib/waitlistMatch.js';

const at = (iso: string) => Timestamp.fromMillis(Date.parse(iso));
const booking = (startsAt: string, endsAt: string) =>
  ({ startsAt: at(startsAt), endsAt: at(endsAt), serviceName: 'Glow Facial' }) as unknown as BookingDoc;

describe('freedTimeOf (JOURNEY-19)', () => {
  const before = booking('2026-10-03T13:00:00.000Z', '2026-10-03T14:00:00.000Z');
  const moved = booking('2026-10-05T17:00:00.000Z', '2026-10-05T18:00:00.000Z');

  it('a cancel frees the booking\'s own time', () => {
    expect(freedTimeOf('cancelled', before, before)).toBe(before);
  });

  it('a move frees the time the booking left, not the one it took', () => {
    const freed = freedTimeOf('rescheduled', before, moved);
    expect(freed?.startsAt.toMillis()).toBe(Date.parse('2026-10-03T13:00:00.000Z'));
    expect(freed?.endsAt.toMillis()).toBe(Date.parse('2026-10-03T14:00:00.000Z'));
    expect(freed?.serviceName).toBe('Glow Facial');
  });

  it('frees nothing for a move that kept its time, a confirmation or a late arrival', () => {
    expect(freedTimeOf('rescheduled', before, before)).toBeUndefined();
    expect(freedTimeOf('confirmed', before, moved)).toBeUndefined();
    expect(freedTimeOf('late', before, moved)).toBeUndefined();
  });
});
