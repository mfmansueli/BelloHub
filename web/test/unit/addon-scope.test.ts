import { describe, expect, it } from 'vitest';

import type { PublicAddOn } from '../../src/api/types';
import { addOnsFor, categoryKey, showsWith } from '../../src/app/booking/addOnScope';
import { rebookOfferState } from '../../src/app/booking/rebookOffer';

// D190: the page offers an add-on only next to the services it shows with, by the server's rule.
const facial = { id: '11111111-1111-4111-8111-111111111111', name: 'Facial', durationMinutes: 60, category: 'Rosto' };
const laser = { id: '44444444-4444-4444-8444-444444444444', name: 'Laser', durationMinutes: 30, category: 'Depilação' };
const plain = { id: '22222222-2222-4222-8222-222222222222', name: 'Brows', durationMinutes: 30 };
const mask: PublicAddOn = { id: 'a', name: 'Mask', minutes: 15 };
const scrub: PublicAddOn = { id: 'b', name: 'Scrub', minutes: 10, showsWithServiceIDs: [facial.id.toUpperCase()] };
const gel: PublicAddOn = { id: 'c', name: 'Gel', minutes: 5, showsWithServiceIDs: [], showsWithCategories: [' DEPILACAO '] };
const all = [mask, scrub, gel];

describe('add-ons that show only with some services (D190)', () => {
  it('offers an add-on with no lists next to every service', () => {
    expect([facial, laser, plain].every((service) => showsWith(mask, service))).toBe(true);
    expect(showsWith({ ...mask, showsWithServiceIDs: [], showsWithCategories: [] }, plain)).toBe(true);
  });

  it('offers the rest only next to a listed service or a service in a listed category', () => {
    expect(addOnsFor(facial, all).map((addOn) => addOn.id)).toEqual(['a', 'b']);
    expect(addOnsFor(laser, all).map((addOn) => addOn.id)).toEqual(['a', 'c']);
    expect(addOnsFor(plain, all).map((addOn) => addOn.id)).toEqual(['a']);
  });

  it('before a service is chosen, offers only the add-ons that go with every service', () => {
    expect(addOnsFor(undefined, all)).toEqual([mask]);
  });

  it('compares categories with spaces, case and accents ignored, as the app and the server do', () => {
    expect(categoryKey('  Hair   Removál ')).toBe('hair removal');
    expect(categoryKey('Depilação')).toBe(categoryKey('DEPILACAO'));
  });

  it('asks the client to choose again when a rebooked add-on no longer goes with the service', () => {
    const profile = {
      services: [facial, laser], addOns: all, booking: { maxGuests: 2 },
    } as unknown as Parameters<typeof rebookOfferState>[0];
    expect(rebookOfferState(profile, { serviceId: facial.id, optionIds: [], addOnIds: ['b'] }, 0)).toBe('ready');
    expect(rebookOfferState(profile, { serviceId: laser.id, optionIds: [], addOnIds: ['b'] }, 0)).toBe('offer');
  });
});
