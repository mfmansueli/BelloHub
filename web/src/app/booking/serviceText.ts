// The words of a service row and of a category row, in the page language. One owner, so the home, the choice screen
// and the bottom bar describe a service the same way (D182, D183, D184).

import type { PublicService } from '../../api/types';
import type { Translate } from '../../i18n';
import type { Formatter } from '../../lib/format';
import { serviceDetail } from './serviceOptions';
import type { ServiceBlock } from './serviceBlocks';

/** Under a service's name: its length, its options ("60 min or 90 min", "8 options") or a package's terms. */
export function serviceDetailText(service: PublicService, format: Formatter, t: Translate): string {
  const detail = serviceDetail(service);
  switch (detail.kind) {
    case 'minutes':
      return format.minutes(detail.minutes);
    case 'twoOptions':
      return t('bk2.options.two', { first: detail.first, second: detail.second });
    case 'options':
      return t('bk2.options.count', { count: detail.count });
    case 'package':
      return [
        t('bk2.package.sessions', { count: detail.sessions }),
        t('bk2.package.every', { count: detail.intervalWeeks }),
        t('bk2.package.each', { minutes: format.minutes(detail.minutes) }),
      ].join(' · ');
  }
}

/** A block's title: her category, "Packages" or "Other services". */
export function blockTitle(block: ServiceBlock, t: Translate): string {
  switch (block.kind) {
    case 'category':
      return block.name;
    case 'packages':
      return t('bk2.packages');
    case 'uncategorized':
      return t('bk2.other');
  }
}

/** How many services (or packages) a block holds. */
export function blockCountText(block: ServiceBlock, t: Translate): string {
  return t(block.kind === 'packages' ? 'bk1.packageCount' : 'bk1.serviceCount', { count: block.services.length });
}
