// D190 "Shows with": an add-on may go only with some services or categories. The page offers it only there; the
// server refuses any other pairing with the same rule (firebase/functions/src/lib/addOnScope.ts).

import type { PublicAddOn, PublicService } from '../../api/types';

/** A category name compared as the app and the server compare them: spaces collapsed, case and accents ignored. */
export function categoryKey(name: string): string {
  return name.trim().split(/\s+/u).join(' ').normalize('NFD').replace(/\p{M}/gu, '').toLocaleLowerCase('en');
}

/** Whether `addOn` goes with `service`. Both lists empty or absent: every service. */
export function showsWith(addOn: PublicAddOn, service: Pick<PublicService, 'id' | 'category'>): boolean {
  const ids = addOn.showsWithServiceIDs ?? [];
  const categories = addOn.showsWithCategories ?? [];
  if (ids.length === 0 && categories.length === 0) return true;
  if (ids.some((id) => id.toLowerCase() === service.id.toLowerCase())) return true;
  const category = service.category === undefined ? '' : categoryKey(service.category);
  return category !== '' && categories.some((name) => categoryKey(name) === category);
}

/** The add-ons the page offers next to `service`, in her order. With no service chosen yet, only the ones that go with
 *  every service. */
export function addOnsFor(service: Pick<PublicService, 'id' | 'category'> | undefined, addOns: readonly PublicAddOn[]): PublicAddOn[] {
  return addOns.filter((addOn) => service === undefined
    ? (addOn.showsWithServiceIDs ?? []).length === 0 && (addOn.showsWithCategories ?? []).length === 0
    : showsWith(addOn, service));
}
