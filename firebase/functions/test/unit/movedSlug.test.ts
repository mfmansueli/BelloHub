import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { liveAddress } from '../../src/lib/movedSlug.js';

const NOW = Date.UTC(2026, 9, 1, 15, 0);

describe('liveAddress (D62-10)', () => {
  it('follows an address she left while its move lasts', () => {
    expect(liveAddress('maria', { movedTo: 'maria-new', expiresAt: Timestamp.fromMillis(NOW + 1) }, NOW)).toBe('maria-new');
  });

  it('keeps the address itself when it is hers, unknown, or its move is over', () => {
    expect(liveAddress('maria', {}, NOW)).toBe('maria');
    expect(liveAddress('maria', undefined, NOW)).toBe('maria');
    expect(liveAddress('maria', { movedTo: 'maria-new', expiresAt: Timestamp.fromMillis(NOW) }, NOW)).toBe('maria');
  });
});
