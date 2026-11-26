import { describe, expect, it } from 'vitest';

import { allowedStep, emptyDraft, initialState, reduce, type RecalledResult } from '../../src/app/booking/machine';
import { readEntry } from '../../src/app/booking/recall';

const booked = { status: 'confirmed', bookingId: 'bk1', manageToken: 'abc', startsAt: '2026-10-01T18:00:00Z', endsAt: '2026-10-01T19:30:00Z', timeZoneID: 'America/Sao_Paulo', serviceName: 'Brazilian Glow', emailSent: true } as const;

function makeRecalled(overrides: Partial<RecalledResult> = {}): RecalledResult {
  return { result: booked, serviceId: 'brazilian', addOnIds: ['brow'], guests: 1, startsAt: booked.startsAt, firstName: 'Helena', ...overrides };
}

describe('Bk-8 and Bk-10 after a reload (WEB-16)', () => {
  it('restores the answer and the choice, and opens the screen of that answer', () => {
    const state = reduce(initialState(emptyDraft('maria', 'BR', 'key')), { type: 'recall', recalled: makeRecalled() });

    expect(state.result).toEqual(booked);
    expect(state.draft).toMatchObject({ serviceId: 'brazilian', addOnIds: ['brow'], guests: 1, startsAt: booked.startsAt, name: 'Helena' });
    expect(allowedStep('booked', state)).toBe('booked');
  });

  it('a request opens Bk-10', () => {
    const state = reduce(initialState(emptyDraft('maria', 'BR', 'key')), { type: 'recall', recalled: makeRecalled({ result: { ...booked, status: 'pendingApproval' } }) });

    expect(allowedStep('review', state)).toBe('review');
  });

  it('reads only an entry of the same page, with a known answer', () => {
    const entry = { bhBooking: { slug: 'maria', ...makeRecalled() } };

    expect(readEntry(entry, 'maria')).toEqual(makeRecalled());
    expect(readEntry(entry, 'other')).toBeNull();
    expect(readEntry(null, 'maria')).toBeNull();
    expect(readEntry({ bhBooking: { slug: 'maria', result: { status: 'slotTaken' } } }, 'maria')).toBeNull();
    expect(readEntry({ bhBooking: { slug: 'maria', result: booked, addOnIds: [1, 'x'], guests: 'two' } }, 'maria')).toMatchObject({ addOnIds: ['x'], guests: 0, serviceId: null, firstName: '' });
  });
});
