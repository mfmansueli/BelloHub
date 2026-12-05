import { readFileSync } from 'node:fs';

import { describe, expect, it } from 'vitest';

import type { PublicAddOn, PublicService } from '../../src/api/types';
import { composedName, serviceMinutes, totals } from '../../src/app/booking/summary';

// D183: the page's length rule and the app's (VisitDuration, ServiceOptionRules) give the same answers. The cases come
// from the shared rules fixture the Swift code generates (firebase/scripts/rules-fixtures); the server reads it too.
interface Case {
  name: string;
  service: PublicService;
  optionIds: string[];
  addOnMinutes: number[];
  guests: number;
  expected: { valid: boolean; serviceName?: string; serviceMinutes?: number; totalMinutes?: number; price?: number | null };
}

const fixture = JSON.parse(
  readFileSync(new URL('../../../firebase/functions/test/fixtures/rules.fixture.json', import.meta.url), 'utf8')
) as { serviceOptions: Case[] };

describe('the page counts a visit with options like the app and the server', () => {
  it('reads the shared cases', () => {
    expect(fixture.serviceOptions.length).toBeGreaterThanOrEqual(12);
  });

  describe.each(fixture.serviceOptions.filter((test) => test.expected.valid))('$name', ({ service, optionIds, addOnMinutes, guests, expected }) => {
    it('gives the same name and length', () => {
      const chosen = (service.options ?? []).filter((option) => optionIds.includes(option.id));
      const addOns: PublicAddOn[] = addOnMinutes.map((minutes, index) => ({ id: `a${index}`, name: `Add-on ${index}`, minutes }));
      expect(composedName(service, chosen)).toBe(expected.serviceName);
      expect(serviceMinutes(service, chosen)).toBe(expected.serviceMinutes);
      expect(totals(service, addOns, guests, chosen).totalMinutes).toBe(expected.totalMinutes);
    });
  });

  it('shows the price of the chosen options by the service\'s display rule', () => {
    const service: PublicService = {
      id: 's', name: 'Laser', durationMinutes: 10, price: { display: 'startingFrom', amount: 40 },
      options: [{ id: 'a', name: 'Underarm', minutes: 10, price: 40 }, { id: 'b', name: 'Legs', minutes: 40 }]
    };
    const [underarm, legs] = service.options ?? [];
    if (!underarm || !legs) throw new Error('fixture');
    expect(totals(service, [], 0, [underarm]).price).toEqual({ kind: 'amount', amount: 40 });
    expect(totals(service, [], 1, [underarm, legs]).price).toEqual({ kind: 'startingFrom', amount: 80 });
    expect(totals(service, [], 0, [legs]).price).toBeNull();
    expect(totals({ ...service, price: { display: 'onRequest' } }, [], 0, [underarm]).price).toEqual({ kind: 'onRequest' });
  });
});
