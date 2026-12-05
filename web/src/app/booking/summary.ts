// Time and price of a booking (D19): add-ons add time, and guests come in sequence, so the visit occupies the
// total. A price is information only (no payment exists anywhere in the product) and is shown only if she shows it.
// An add-on's price is free text (`priceText`, API.md section 4) and is never added to the service price.
// D183: a service with options takes the chosen options' minutes (added up) instead of its own. The same rule as the
// app's VisitDuration and the server's totalMinutes, kept equal by the shared rules fixture (test/unit/summary-fixture).

import type { PublicAddOn, PublicService, PublicServiceOption } from '../../api/types';

export type PriceSummary =
  | { readonly kind: 'amount'; readonly amount: number }
  | { readonly kind: 'startingFrom'; readonly amount: number }
  | { readonly kind: 'onRequest' };

export interface Totals {
  /** Minutes for the first person: the service plus the selected add-ons. */
  readonly perPersonMinutes: number;
  /** Minutes the visit occupies: one person after another. */
  readonly totalMinutes: number;
  readonly people: number;
  readonly price: PriceSummary | null;
}

export function servicePrice(service: PublicService): PriceSummary | null {
  const price = service.price;
  if (price === undefined) return null;
  switch (price.display) {
    case 'onRequest':
      return { kind: 'onRequest' };
    case 'show':
      return price.amount === undefined ? null : { kind: 'amount', amount: price.amount };
    case 'startingFrom':
      return price.amount === undefined ? { kind: 'onRequest' } : { kind: 'startingFrom', amount: price.amount };
  }
}

/** One person's service minutes: the chosen options added up, or the service's own minutes without options. */
export function serviceMinutes(service: PublicService, options: readonly PublicServiceOption[] = []): number {
  return options.length === 0
    ? Math.max(service.durationMinutes, 0)
    : options.reduce((sum, option) => sum + Math.max(option.minutes, 0), 0);
}

/** "Laser hair removal: Underarm + Upper lip", options in her order: the name the booking will carry (D183). */
export function composedName(service: PublicService, options: readonly PublicServiceOption[]): string {
  const chosen = (service.options ?? []).filter((option) => options.some((picked) => picked.id === option.id));
  return chosen.length === 0 ? service.name : `${service.name}: ${chosen.map((option) => option.name).join(' + ')}`;
}

/** The price of the chosen options, by the service's display rule: their sum when each has a price, "from" the sum
 *  when some do not, nothing when none does. */
function optionsPrice(service: PublicService, options: readonly PublicServiceOption[]): PriceSummary | null {
  const base = servicePrice(service);
  if (base === null || base.kind === 'onRequest') return base;
  const priced = options.flatMap((option) => (option.price === undefined ? [] : [option.price]));
  if (priced.length === 0) return null;
  const amount = Math.round(priced.reduce((sum, price) => sum + price, 0) * 100) / 100;
  return priced.length === options.length ? { kind: 'amount', amount } : { kind: 'startingFrom', amount };
}

export function totals(
  service: PublicService,
  addOns: readonly PublicAddOn[],
  guests: number,
  options: readonly PublicServiceOption[] = []
): Totals {
  const minutes = serviceMinutes(service, options);
  const addOnMinutes = addOns.reduce((sum, addOn) => sum + addOn.minutes, 0);
  const people = 1 + Math.max(0, guests);
  const base = options.length === 0 ? servicePrice(service) : optionsPrice(service, options);
  let price: PriceSummary | null = base;
  if (base !== null && base.kind !== 'onRequest') price = { kind: base.kind, amount: base.amount * people };
  return { perPersonMinutes: minutes + addOnMinutes, totalMinutes: minutes * people + addOnMinutes, people, price };
}

/** The selected add-ons of a draft, in the order the professional offers them, ignoring ids that no longer exist. */
export function selectedAddOns(all: readonly PublicAddOn[], ids: readonly string[]): PublicAddOn[] {
  return all.filter((addOn) => ids.includes(addOn.id));
}
