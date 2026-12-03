import { describe, expect, it } from 'vitest';

import { cutDistance } from '../../src/components/useUncutSlots';

const rows = [{ top: 700, bottom: 748 }, { top: 758, bottom: 806 }];

describe('cutDistance (no row of times is left half under the bar)', () => {
  it('is the hidden part of the row the bar cuts', () => {
    expect(cutDistance(rows, 720)).toBe(28);
    expect(cutDistance(rows, 759.5)).toBe(47);
  });

  it('is nothing when the bar falls between rows, on an edge, or after them', () => {
    expect(cutDistance(rows, 750)).toBe(0);
    expect(cutDistance(rows, 748)).toBe(0);
    expect(cutDistance(rows, 900)).toBe(0);
    expect(cutDistance([], 700)).toBe(0);
  });
});
