import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

import { MOVED_SLUG_DAYS } from '../../src/config/limits.js';

// Limits the app also states to her (docs/flows/business-settings.md 6.8): contracts/limits.json is the one shared
// copy, read here and, through scripts/sync-server-contract.sh, by the app's tests (SharedLimitsTests). A change of
// MOVED_SLUG_DAYS fails here until the file says the same, and the app fails until AddressChangeRule.redirectDays does.
const shared = JSON.parse(
  readFileSync(fileURLToPath(new URL('../../contracts/limits.json', import.meta.url)), 'utf8')
) as { movedSlugDays?: unknown };

describe('contracts/limits.json (limits the app also promises)', () => {
  it('says how long an old booking address keeps leading to the new one, as claimSlug applies it', () => {
    expect(shared.movedSlugDays).toBe(MOVED_SLUG_DAYS);
  });
});
