import { describe, expect, it } from 'vitest';

import { closedStatus } from '../../src/owner/closeBookingByOwner.js';

describe('closedStatus (JOURNEY-04)', () => {
  it('closes a visit that was on, or corrects one she already closed', () => {
    for (const current of ['confirmed', 'completed', 'noShow'] as const) {
      expect(closedStatus(current, 'completed')).toBe('completed');
      expect(closedStatus(current, 'noShow')).toBe('noShow');
      expect(closedStatus(current, 'reopened')).toBe('confirmed');
    }
  });

  it('refuses a request, a cancelled and a declined booking', () => {
    for (const current of ['pendingApproval', 'cancelledByClient', 'cancelledByPro', 'declined'] as const) {
      for (const outcome of ['completed', 'noShow', 'reopened'] as const) {
        expect(closedStatus(current, outcome)).toBeNull();
      }
    }
  });
});
