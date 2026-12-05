import { describe, expect, it } from 'vitest';

import type { PublicService } from '../../src/api/types';
import { currentRebookMinutes, rebookOfferState } from '../../src/app/booking/rebookOffer';

const laser: PublicService = {
  id: 'laser', name: 'Laser', durationMinutes: 10, optionChoice: 'oneOrMore',
  options: [{ id: 'underarm', name: 'Underarm', minutes: 10 }, { id: 'lip', name: 'Upper lip', minutes: 15 }],
};
const massage: PublicService = {
  id: 'massage', name: 'Massage', durationMinutes: 60,
  options: [{ id: 'sixty', name: '60 min', minutes: 60 }, { id: 'ninety', name: '90 min', minutes: 90 }],
};
const profile = {
  services: [{ id: 'facial', name: 'Facial', durationMinutes: 60 }, laser, massage],
  addOns: [{ id: 'mask', name: 'Mask', minutes: 15 }],
  booking: { maxGuests: 2 as const },
};
const choice = (serviceId: string, addOnIds: string[] = [], optionIds: string[] = []) => ({ serviceId, optionIds, addOnIds });

describe('rebook offer eligibility', () => {
  it('keeps the exact offer when service, add-ons and guests are still bookable', () => {
    expect(rebookOfferState(profile, choice('facial', ['mask']), 2)).toBe('ready');
    expect(currentRebookMinutes(profile, choice('facial', ['mask']), 2)).toBe(195);
  });

  it('does not silently reduce a manual visit with three or four guests', () => {
    expect(rebookOfferState(profile, choice('facial'), 3)).toBe('guests');
    expect(rebookOfferState(profile, choice('facial'), 4)).toBe('guests');
  });

  it('does not offer a removed service or add-on', () => {
    expect(rebookOfferState(profile, choice('retired'), 0)).toBe('offer');
    expect(rebookOfferState(profile, choice('facial', ['retired']), 0)).toBe('offer');
  });

  it('does not offer a visit longer than the server maximum', () => {
    expect(rebookOfferState({ ...profile, services: [{ id: 'long', name: 'Long', durationMinutes: 300 }] },
      choice('long'), 2)).toBe('offer');
  });

  it('offers the same options again, their minutes added up (D183)', () => {
    expect(currentRebookMinutes(profile, choice('laser', [], ['underarm', 'lip']), 0)).toBe(25);
    expect(currentRebookMinutes(profile, choice('massage', ['mask'], ['ninety']), 1)).toBe(90 * 2 + 15);
    expect(rebookOfferState(profile, choice('laser', [], ['lip']), 0)).toBe('ready');
  });

  it('asks the client to choose again when an option is gone, missing, or one too many', () => {
    expect(rebookOfferState(profile, choice('laser', [], ['retired']), 0)).toBe('offer');
    expect(rebookOfferState(profile, choice('laser'), 0)).toBe('offer');
    expect(rebookOfferState(profile, choice('massage', [], ['sixty', 'ninety']), 0)).toBe('offer');
  });
});
