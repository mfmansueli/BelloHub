import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { bookingAttemptId, nextAttempt } from '../../src/lib/bookingAttempts.js';
import { deletionNotice } from '../../src/lib/deletion.js';

const HOUR = 3_600_000;
const NOW = Date.UTC(2026, 9, 1, 15, 0);
const input = {
  ownerUid: 'pro-1',
  phoneHash: 'hash-1',
  client: { name: 'Ana Costa', phone: '+5511987654321' },
  cause: 'noShows' as const,
  serviceName: 'Glow Facial',
  startsAt: NOW + 24 * HOUR
};

describe('nextAttempt (SV-03)', () => {
  it('pushes the first try and keeps the client, the cause, the service and the time wanted', () => {
    const { doc, pushes } = nextAttempt(undefined, input, NOW);
    expect(pushes).toBe(true);
    expect(doc).toMatchObject({ ownerUid: 'pro-1', client: input.client, cause: 'noShows', serviceName: 'Glow Facial', attempts: 1 });
    expect(doc.firstAt.toMillis()).toBe(NOW);
    expect(doc.notifiedAt?.toMillis()).toBe(NOW);
    expect(doc.expiresAt.toMillis()).toBe(NOW + 30 * 24 * HOUR);
  });

  it('counts a second try the same day without a push, and pushes again a day later', () => {
    const first = nextAttempt(undefined, input, NOW).doc;
    const second = nextAttempt(first, input, NOW + 3 * HOUR);
    expect(second.pushes).toBe(false);
    expect(second.doc.attempts).toBe(2);
    expect(second.doc.firstAt.toMillis()).toBe(NOW);
    expect(second.doc.notifiedAt?.toMillis()).toBe(NOW);
    const third = nextAttempt(second.doc, input, NOW + 24 * HOUR);
    expect(third.pushes).toBe(true);
    expect(third.doc.notifiedAt?.toMillis()).toBe(NOW + 24 * HOUR);
  });

  it('keeps one document per client and professional', () => {
    expect(bookingAttemptId('pro-1', 'hash-1')).toBe(bookingAttemptId('pro-1', 'hash-1'));
    expect(bookingAttemptId('pro-1', 'hash-1')).not.toBe(bookingAttemptId('pro-2', 'hash-1'));
    expect(bookingAttemptId('pro-1', 'hash-1')).not.toBe(bookingAttemptId('pro-1', 'hash-2'));
  });
});

describe('deletionNotice (SV-04, J4 step 6)', () => {
  const visit = (status: 'confirmed' | 'pendingApproval' | 'cancelledByPro' | 'completed', startsIn: number, extra: { email?: string; verification?: 'whatsapp' } = { email: 'ana@example.com' }) => ({
    status,
    startsAt: Timestamp.fromMillis(NOW + startsIn),
    ...(extra.verification ? { verification: extra.verification } : {}),
    client: extra.email ? { email: extra.email } : {}
  });

  it('cancels a confirmed visit ahead and declines a request ahead', () => {
    expect(deletionNotice(visit('confirmed', HOUR), NOW)).toBe('bookingCancelled');
    expect(deletionNotice(visit('pendingApproval', HOUR), NOW)).toBe('bookingDeclined');
  });

  it('says nothing for a visit that has started, a closed or cancelled one, an unverified request or no e-mail', () => {
    expect(deletionNotice(visit('confirmed', -HOUR), NOW)).toBeNull();
    expect(deletionNotice(visit('completed', HOUR), NOW)).toBeNull();
    expect(deletionNotice(visit('cancelledByPro', HOUR), NOW)).toBeNull();
    expect(deletionNotice(visit('pendingApproval', HOUR, { email: 'ana@example.com', verification: 'whatsapp' }), NOW)).toBeNull();
    expect(deletionNotice(visit('confirmed', HOUR, {}), NOW)).toBeNull();
  });
});
