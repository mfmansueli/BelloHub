import { describe, expect, it } from 'vitest';

import { pickNotice } from '../../src/lib/noticeLevels';

describe('pickNotice (D125: one notice per place)', () => {
  it('shows nothing when no notice applies', () => {
    expect(pickNotice([{ key: 'a', level: 3, when: false }, { key: 'b', level: 1, when: false }])).toBeNull();
    expect(pickNotice([])).toBeNull();
  });

  it('a card (level 3) wins over a status line (level 1) wherever it sits in the list', () => {
    expect(pickNotice([{ key: 'line', level: 1, when: true }, { key: 'card', level: 3, when: true }])).toBe('card');
  });

  it('between two of the same level, the first in the place order wins', () => {
    expect(pickNotice([{ key: 'paused', level: 3, when: true }, { key: 'pausedForYou', level: 3, when: true }])).toBe('paused');
    expect(pickNotice([{ key: 'askedMove', level: 1, when: true }, { key: 'declinedMove', level: 1, when: true }])).toBe('askedMove');
  });

  it('skips the notices that do not apply, so the next one shows once the first is resolved', () => {
    const choices = (paused: boolean) => [
      { key: 'paused', level: 3, when: paused },
      { key: 'approval', level: 1, when: true },
    ] as const;
    expect(pickNotice(choices(true))).toBe('paused');
    expect(pickNotice(choices(false))).toBe('approval');
  });
});
