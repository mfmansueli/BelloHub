import { describe, expect, it } from 'vitest';

import { shortestOfferMinutes } from '../../src/lib/calendar.js';
import type { PublicProfileDoc } from '../../src/lib/docs.js';
import { totalMinutes } from '../../src/lib/rules.js';
import { chosenOptions, composedName, isValidChoice, optionsPrice, serviceMinutesOf, shortestMinutes } from '../../src/lib/serviceOptions.js';
import { loadRulesFixture } from '../support/fixture.js';

const fixture = loadRulesFixture();

describe('options inside a service mirror the iOS ServiceOptionRules and VisitDuration (D183)', () => {
  it('has the cases of the Swift generator', () => {
    expect(fixture.serviceOptions.length).toBeGreaterThanOrEqual(12);
    expect(fixture.serviceOptions.some((test) => !test.expected.valid)).toBe(true);
  });

  describe.each(fixture.serviceOptions)('$name', ({ service, optionIds, addOnMinutes, guests, expected }) => {
    it('allows the same choices and gives the same name, length and price as the app', () => {
      expect(isValidChoice(service, optionIds)).toBe(expected.valid);
      expect(shortestMinutes(service)).toBe(expected.shortestMinutes);
      if (!expected.valid) {
        expect(() => chosenOptions(service, optionIds)).toThrow();
        return;
      }
      const chosen = chosenOptions(service, optionIds);
      const perPerson = serviceMinutesOf(service.durationMinutes, chosen.map((option) => option.minutes));
      expect(composedName(service.name, chosen.map((option) => option.name))).toBe(expected.serviceName);
      expect(perPerson).toBe(expected.serviceMinutes);
      expect(totalMinutes(perPerson, addOnMinutes, guests)).toBe(expected.totalMinutes);
      // A plain service's own price is not part of these cases (the server keeps no price for it).
      if (chosen.length > 0) expect(optionsPrice(chosen, undefined) ?? null).toBe(expected.price);
    });
  });

  it('"Keep my day compact" measures a service with options by its shortest option, with its extra time', () => {
    const profile = {
      services: [
        { id: 'a', name: 'Facial', durationMinutes: 60 },
        { id: 'b', name: 'Laser', durationMinutes: 60, prepMinutes: 5, options: [{ id: 'o1', name: 'Lip', minutes: 10 }, { id: 'o2', name: 'Legs', minutes: 40 }] }
      ]
    } as unknown as PublicProfileDoc;
    expect(shortestOfferMinutes(profile)).toBe(15);
  });
});
