// Bk-1's services (D182). More than 2 blocks: one row per category, with how many services it holds and its lowest
// price; tapping one opens the choice screen at that category, fully open. Up to 2 blocks: every service in view, with
// the two titles when there are two.

import type { JSX } from 'preact';

import type { PublicProfile, PublicService } from '../../api/types';
import { useFormatter } from '../../app/context';
import { navigate, slugRoute } from '../../app/router';
import { dispatchBooking } from '../../app/booking/store';
import { focusCategory } from '../../app/booking/categoryFocus';
import { priceText } from '../../app/booking/priceText';
import { lowestPrice, serviceBlocks, showsTitles, startsClosed } from '../../app/booking/serviceBlocks';
import { blockCountText, blockTitle, serviceDetailText } from '../../app/booking/serviceText';
import { servicePrice } from '../../app/booking/summary';
import { Icon } from '../../components/Icon';
import { useI18n } from '../../i18n';

export function HomeServices({ profile, accepting }: { profile: PublicProfile; accepting: boolean }): JSX.Element {
  const { t } = useI18n();
  const format = useFormatter();
  const blocks = serviceBlocks(profile.services, profile.categoryOrder);

  if (startsClosed(blocks)) {
    return (
      <ul class="card card-flush list mt-sm" data-testid="categories">
        {blocks.map((block) => {
          const lowest = lowestPrice(block);
          return (
            <li key={block.key}>
              <button
                type="button"
                class="list-row"
                data-testid={`category-${block.key}`}
                disabled={!accepting}
                onClick={() => {
                  focusCategory(profile.slug, block.key);
                  navigate(slugRoute(profile.slug, 'service'));
                }}
              >
                <span class="grow">
                  <bdi class="strong">{blockTitle(block, t)}</bdi>
                  <span class="sub">{blockCountText(block, t)}</span>
                </span>
                {lowest === null ? null : <span class="end">{t('price.from', { price: format.money(lowest) })}</span>}
                <Icon name="chevron" class="icon-quiet" />
              </button>
            </li>
          );
        })}
      </ul>
    );
  }

  const titles = showsTitles(blocks);
  const row = (service: PublicService): JSX.Element => (
    <li key={service.id}>
      <button
        type="button"
        class="list-row"
        data-testid={`service-${service.id}`}
        disabled={!accepting}
        onClick={() => {
          dispatchBooking(profile.slug, profile.regionCode, { type: 'preselect', serviceId: service.id });
          navigate(slugRoute(profile.slug, 'service'));
        }}
      >
        <span class="grow">
          <bdi class="strong">{service.name}</bdi>
          <span class="sub">{serviceDetailText(service, format, t)}</span>
        </span>
        <span class="end">{priceText(servicePrice(service), format, t)}</span>
      </button>
    </li>
  );

  if (!titles) {
    return (
      <ul class="card card-flush list mt-sm" data-testid="services" hidden={profile.services.length === 0}>
        {profile.services.map(row)}
      </ul>
    );
  }
  return (
    <div data-testid="services">
      {blocks.map((block, index) => (
        <div key={block.key} role="group" aria-labelledby={`home-block-${index}`} class="mt-md" data-testid={`block-${block.key}`}>
          <h3 id={`home-block-${index}`} class="meta strong">
            <bdi>{blockTitle(block, t)}</bdi>
          </h3>
          <ul class="card card-flush list mt-sm">{block.services.map(row)}</ul>
        </div>
      ))}
    </div>
  );
}
