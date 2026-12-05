import { describe, expect, it } from 'vitest';

import type { PublicService } from '../../src/api/types';
import { draftChoice } from '../../src/app/booking/choice';
import { allowedStep, emptyDraft, initialState, reduce } from '../../src/app/booking/machine';
import { lowestPrice, serviceBlocks, showsTitles, startsClosed, visibleServices } from '../../src/app/booking/serviceBlocks';
import { optionsReady, selectedOptions, serviceDetail, serviceSearchText, toggleOption } from '../../src/app/booking/serviceOptions';
import { prefetchChoice } from '../../src/app/booking/slotsPrefetch';
import { parseDraft, serializeDraft } from '../../src/app/booking/store';
import { filterChoices } from '../../src/lib/choiceSearch';

// D182 (categories are blocks), D183 (options inside a service) and D184 (packages) on the booking page.
const service = (id: string, category?: string, extra: Partial<PublicService> = {}): PublicService => ({
  id, name: id, durationMinutes: 30, ...(category === undefined ? {} : { category }), ...extra,
});
const laser = service('laser', 'Hair removal', {
  durationMinutes: 10, price: { display: 'startingFrom', amount: 40 }, optionChoice: 'oneOrMore',
  options: [{ id: 'underarm', name: 'Underarm', minutes: 15, price: 60 }, { id: 'lip', name: 'Upper lip', minutes: 10, price: 40 }],
});
const massage = service('massage', 'Body', {
  durationMinutes: 60, options: [{ id: 'sixty', name: '60 min', minutes: 60 }, { id: 'ninety', name: '90 min', minutes: 90 }],
});
const pack = service('pack', 'Body', { kind: 'package', package: { serviceId: 'massage', sessions: 10, intervalWeeks: 1 }, price: { display: 'show', amount: 1200 } });

describe('service blocks (D182)', () => {
  it('has no block for no services, and one untitled open block for one category', () => {
    expect(serviceBlocks([])).toEqual([]);
    const one = serviceBlocks([service('a', 'Face'), service('b', ' face ')]);
    expect(one.map((block) => block.services.length)).toEqual([2]);
    expect(showsTitles(one)).toBe(false);
    expect(startsClosed(one)).toBe(false);
  });

  it('titles 2 blocks and keeps them open; more than 2 start closed, with 3 services each', () => {
    const two = serviceBlocks([service('a', 'Face'), service('b', 'Body')]);
    expect(showsTitles(two)).toBe(true);
    expect(startsClosed(two)).toBe(false);
    const three = serviceBlocks([service('a', 'Face'), service('b', 'Face'), service('c', 'Face'), service('d', 'Face'), service('e', 'Body'), service('f')]);
    expect(startsClosed(three)).toBe(true);
    const face = three[0];
    if (face === undefined) throw new Error('blocks');
    expect(visibleServices(face, false).map((item) => item.id)).toEqual(['a', 'b', 'c']);
    expect(visibleServices(face, true)).toHaveLength(4);
  });

  it('puts her order first, then first-seen categories, then services without one, then packages', () => {
    const blocks = serviceBlocks([pack, service('a', 'Face'), service('b'), service('c', 'Nails'), massage], ['body']);
    expect(blocks.map((block) => block.kind === 'category' ? block.name : block.kind)).toEqual(['Body', 'Face', 'Nails', 'uncategorized', 'packages']);
  });

  it('counts the packages block toward the 2-block rule', () => {
    expect(startsClosed(serviceBlocks([service('a', 'Face'), service('b', 'Body'), pack]))).toBe(true);
    expect(startsClosed(serviceBlocks([service('a', 'Face'), pack]))).toBe(false);
  });

  it('gives a block the lowest price she shows, "from" prices by their amount, never one on request', () => {
    const [block] = serviceBlocks([laser, service('x', 'Hair removal', { price: { display: 'show', amount: 90 } }), service('y', 'Hair removal', { price: { display: 'onRequest' } })]);
    if (block === undefined) throw new Error('blocks');
    expect(lowestPrice(block)).toBe(40);
    const [none] = serviceBlocks([service('z', 'Face')]);
    if (none === undefined) throw new Error('blocks');
    expect(lowestPrice(none)).toBeNull();
  });
});

describe('options inside a service (D183)', () => {
  it('needs one option, or one or more when the service allows it; none without options', () => {
    expect(optionsReady(service('plain'), [])).toBe(true);
    expect(optionsReady(laser, [])).toBe(false);
    expect(optionsReady(laser, ['underarm', 'lip'])).toBe(true);
    expect(optionsReady(massage, ['sixty', 'ninety'])).toBe(false);
    expect(optionsReady(massage, ['gone'])).toBe(false);
  });

  it('replaces the option of a "one" service and adds to a "one or more" service', () => {
    expect(toggleOption(massage, ['sixty'], 'ninety', true)).toEqual(['ninety']);
    expect(toggleOption(laser, ['underarm'], 'lip', true)).toEqual(['underarm', 'lip']);
    expect(toggleOption(laser, ['underarm', 'lip'], 'underarm', false)).toEqual(['lip']);
    expect(toggleOption(laser, ['gone'], 'lip', true)).toEqual(['lip']);
  });

  it('keeps her order and drops an option she has removed', () => {
    expect(selectedOptions(laser, ['lip', 'gone', 'underarm']).map((option) => option.id)).toEqual(['underarm', 'lip']);
  });

  it('describes a row by its length, its two options, its number of options or its package terms', () => {
    expect(serviceDetail(service('plain'))).toEqual({ kind: 'minutes', minutes: 30 });
    expect(serviceDetail(massage)).toEqual({ kind: 'twoOptions', first: '60 min', second: '90 min' });
    expect(serviceDetail({ ...laser, options: [...(laser.options ?? []), { id: 'legs', name: 'Legs', minutes: 50 }] })).toEqual({ kind: 'options', count: 3 });
    expect(serviceDetail({ ...pack, durationMinutes: 60 })).toEqual({ kind: 'package', sessions: 10, intervalWeeks: 1, minutes: 60 });
  });

  it('finds a service by the name of one of its options', () => {
    expect(filterChoices([laser, massage], 'lip', serviceSearchText, 'en').map((item) => item.id)).toEqual(['laser']);
  });

  it('reads the draft as the composed name, the options added up, guests and add-ons', () => {
    const profile = { services: [laser], addOns: [{ id: 'gel', name: 'Gel', minutes: 5 }] };
    const chosen = draftChoice(profile, { serviceId: 'laser', optionIds: ['lip', 'underarm'], addOnIds: ['gel'], guests: 1 });
    expect(chosen?.name).toBe('laser: Underarm + Upper lip');
    expect(chosen?.totals.totalMinutes).toBe(25 * 2 + 5);
    expect(chosen?.totals.price).toEqual({ kind: 'amount', amount: 200 });
  });
});

describe('the draft carries the options', () => {
  const state = initialState(emptyDraft('maria', 'BR'));

  it('clears the options with another service and the time with other options', () => {
    const picked = reduce(reduce(state, { type: 'preselect', serviceId: 'laser' }), { type: 'setOptions', optionIds: ['lip'] });
    expect(picked.draft.optionIds).toEqual(['lip']);
    const timed = reduce(reduce(picked, { type: 'chooseService', serviceId: 'laser', optionIds: ['lip'], addOnIds: [] }), { type: 'chooseSlot', startsAt: '2026-12-10T13:00:00Z', holdExpiresAt: null });
    expect(reduce(timed, { type: 'setOptions', optionIds: ['underarm'] }).draft.startsAt).toBeNull();
    expect(reduce(picked, { type: 'preselect', serviceId: 'massage' }).draft.optionIds).toEqual([]);
  });

  it('keeps the options in a saved draft, and an old draft reads as none', () => {
    const draft = { ...emptyDraft('maria', 'BR'), serviceId: 'laser', optionIds: ['lip'] };
    expect(parseDraft(serializeDraft(draft), 'maria', 'BR').optionIds).toEqual(['lip']);
    const old = JSON.stringify({ v: 1, draft: { slug: 'maria', serviceId: 'glow', addOnIds: [] } });
    expect(parseDraft(old, 'maria', 'BR').optionIds).toEqual([]);
  });

  it('sends a draft whose option was removed back to the service step', () => {
    const stale = { ...state, draft: { ...state.draft, serviceId: 'laser', optionIds: ['gone'] } };
    expect(allowedStep('time', stale, [laser])).toBe('service');
    expect(allowedStep('time', { ...stale, draft: { ...stale.draft, optionIds: ['lip'] } }, [laser])).toBe('time');
  });

  it('asks for free times only once an option is chosen', () => {
    const profile = { services: [laser], booking: { acceptingBookings: true, requiresApproval: false, maxGuests: 0 as const, maxDaysAhead: 60 } };
    expect(prefetchChoice(profile, { serviceId: 'laser', optionIds: [], addOnIds: [], guests: 0 })).toBeNull();
    expect(prefetchChoice(profile, { serviceId: 'laser', optionIds: ['lip'], addOnIds: [], guests: 0 })?.optionIds).toEqual(['lip']);
    expect(prefetchChoice({ ...profile, services: [laser] }, { serviceId: null, optionIds: [], addOnIds: [], guests: 0 })).toBeNull();
  });
});
