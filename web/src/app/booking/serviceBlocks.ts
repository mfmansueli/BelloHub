// D182: the services of her page as blocks, one per category, the same rule as the app (ServiceCategoryBlocks.swift).
// Her order of the categories comes first (`categoryOrder`); a category missing from it follows in the order it first
// appears. Services with no category come after the named blocks, and packages (D184) form the last block.
// Up to 2 blocks the list is always open (titles only with 2); with more, the blocks start closed and show 3 services.

import type { PublicService } from '../../api/types';
import { categoryKey } from './addOnScope';
import { servicePrice } from './summary';

export type ServiceBlockKind = 'category' | 'uncategorized' | 'packages';

export interface ServiceBlock {
  /** Stable for this page: the category's folded name, `_none` or `_packages`. */
  readonly key: string;
  readonly kind: ServiceBlockKind;
  /** Her own spelling of the category (as first seen); empty for the other kinds. */
  readonly name: string;
  readonly services: readonly PublicService[];
}

/** Up to this many blocks the list is always open. */
export const OPEN_LIMIT = 2;
/** A closed block shows this many services, then "See more". */
export const CLOSED_PREVIEW = 3;

export const UNCATEGORIZED_KEY = '_none';
export const PACKAGES_KEY = '_packages';

/** The blocks of `services`, in order; no services, no blocks. */
export function serviceBlocks(services: readonly PublicService[], order: readonly string[] = []): ServiceBlock[] {
  const named = new Map<string, { name: string; services: PublicService[] }>();
  const uncategorized: PublicService[] = [];
  const packages: PublicService[] = [];
  for (const service of services) {
    if (service.kind === 'package') {
      packages.push(service);
      continue;
    }
    const name = service.category?.trim() ?? '';
    const key = categoryKey(name);
    if (key === '') {
      uncategorized.push(service);
      continue;
    }
    const block = named.get(key);
    if (block === undefined) named.set(key, { name, services: [service] });
    else block.services.push(service);
  }
  const ranked = order.map(categoryKey);
  const rank = (key: string): number => {
    const index = ranked.indexOf(key);
    return index === -1 ? ranked.length : index;
  };
  // A stable sort keeps first-seen order among the categories she has not ordered.
  const blocks: ServiceBlock[] = [...named.entries()]
    .sort(([a], [b]) => rank(a) - rank(b))
    .map(([key, block]) => ({ key, kind: 'category', name: block.name, services: block.services }));
  if (uncategorized.length > 0) blocks.push({ key: UNCATEGORIZED_KEY, kind: 'uncategorized', name: '', services: uncategorized });
  if (packages.length > 0) blocks.push({ key: PACKAGES_KEY, kind: 'packages', name: '', services: packages });
  return blocks;
}

/** More than 2 blocks start closed (the packages block counts). */
export function startsClosed(blocks: readonly ServiceBlock[]): boolean {
  return blocks.length > OPEN_LIMIT;
}

/** Titles only when there is more than one block. */
export function showsTitles(blocks: readonly ServiceBlock[]): boolean {
  return blocks.length > 1;
}

/** The services a block shows: all when open, the first 3 when closed. */
export function visibleServices(block: ServiceBlock, isOpen: boolean): readonly PublicService[] {
  return isOpen ? block.services : block.services.slice(0, CLOSED_PREVIEW);
}

/** The lowest price of a block among the prices she shows ("from" ones count by their amount); null without any. */
export function lowestPrice(block: ServiceBlock): number | null {
  const amounts = block.services.flatMap((service) => {
    const price = servicePrice(service);
    return price === null || price.kind === 'onRequest' ? [] : [price.amount];
  });
  return amounts.length === 0 ? null : Math.min(...amounts);
}
