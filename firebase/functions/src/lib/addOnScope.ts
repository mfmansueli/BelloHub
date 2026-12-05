// D190 "Shows with": an add-on may be offered only next to some services or categories. Both lists empty or absent
// means it goes with every service. The page offers an add-on only where it shows, and the server refuses a booking
// that pairs it with any other service. The web page has the same rule (web/src/app/booking/addOnScope.ts).

import type { ProfileAddOn, ProfileService } from './docs.js';

/** A category name compared the way the app compares them (ServiceCategoryBlocks.key): spaces collapsed, case and
 *  accents ignored. */
export function categoryKey(name: string): string {
  return name.trim().split(/\s+/u).join(' ').normalize('NFD').replace(/\p{M}/gu, '').toLocaleLowerCase('en');
}

/** Whether `addOn` may be booked with `service`. */
export function showsWith(
  addOn: Pick<ProfileAddOn, 'showsWithServiceIDs' | 'showsWithCategories'>,
  service: Pick<ProfileService, 'id' | 'category'>
): boolean {
  const ids = addOn.showsWithServiceIDs ?? [];
  const categories = addOn.showsWithCategories ?? [];
  if (ids.length === 0 && categories.length === 0) return true;
  if (ids.some((id) => id.toLowerCase() === service.id.toLowerCase())) return true;
  const category = service.category === undefined ? '' : categoryKey(service.category);
  return category !== '' && categories.some((name) => categoryKey(name) === category);
}
