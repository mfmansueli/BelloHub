// Bk-2's list of services as blocks, one per category (D182): up to 2 blocks every service is in view; with more,
// each block shows 3 and "See more" opens the rest in place. A block tapped on her page arrives fully open. The chosen
// service opens its options right under it (D183). The search (from 8 services) also finds option names.

import { Fragment, type JSX } from 'preact';
import { useEffect, useMemo, useState } from 'preact/hooks';

import type { PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { priceText } from '../../app/booking/priceText';
import { CLOSED_PREVIEW, serviceBlocks, showsTitles, startsClosed, visibleServices } from '../../app/booking/serviceBlocks';
import { blockTitle, serviceDetailText } from '../../app/booking/serviceText';
import { serviceSearchText } from '../../app/booking/serviceOptions';
import { servicePrice } from '../../app/booking/summary';
import { Option, OptionList } from '../../components/Choices';
import { useI18n } from '../../i18n';
import { filterChoices } from '../../lib/choiceSearch';
import { ServiceOptionsField } from './ServiceOptionsField';

interface Props {
  readonly profile: PublicProfile;
  readonly serviceId: string | null;
  readonly optionIds: readonly string[];
  readonly query: string;
  /** The block her page's category row opened at (categoryFocus.ts); null otherwise. */
  readonly focusKey: string | null;
  readonly onPick: (serviceId: string) => void;
  readonly onOptions: (optionIds: string[]) => void;
}


export function ServiceChoices({ profile, serviceId, optionIds, query, focusKey, onPick, onOptions }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const format = useFormatter();
  const blocks = useMemo(() => serviceBlocks(profile.services, profile.categoryOrder), [profile.services, profile.categoryOrder]);
  const closed = startsClosed(blocks);
  const titles = showsTitles(blocks);
  // Open from the start: the block she tapped on her page, and the block whose chosen service would be hidden.
  const [open, setOpen] = useState<ReadonlySet<string>>(() => {
    const keys = new Set<string>(focusKey === null ? [] : [focusKey]);
    for (const block of blocks) {
      if (block.services.findIndex((service) => service.id === serviceId) >= CLOSED_PREVIEW) keys.add(block.key);
    }
    return keys;
  });
  const focusIndex = blocks.findIndex((block) => block.key === focusKey);
  useEffect(() => {
    if (focusIndex >= 0) document.getElementById(`block-${focusIndex}`)?.scrollIntoView({ block: 'start' });
  }, [focusIndex]);

  const searching = query.trim() !== '';
  const shown = blocks
    .map((block, index) => ({
      block,
      index,
      services: searching ? filterChoices(block.services, query, serviceSearchText, locale) : visibleServices(block, !closed || open.has(block.key)),
    }))
    .filter((entry) => entry.services.length > 0);

  if (shown.length === 0) {
    return (
      <p class="meta" role="status" data-testid="service-no-match">
        {t('bk2.noMatch', { query: query.trim() })}
      </p>
    );
  }

  return (
    <fieldset class="stack">
      <legend class="sr-only">{t('bk2.title')}</legend>
      {shown.map(({ block, index, services }) => {
        const title = blockTitle(block, t);
        const hidden = block.services.length - services.length;
        return (
          <div
            key={block.key}
            id={`block-${index}`}
            role={titles ? 'group' : undefined}
            aria-labelledby={titles ? `block-title-${index}` : undefined}
            data-testid={`block-${block.key}`}
          >
            {titles ? (
              <h2 id={`block-title-${index}`} class="section">
                <bdi>{title}</bdi>
              </h2>
            ) : null}
            <div class={titles ? 'mt-sm' : undefined}>
              <OptionList>
                {services.map((service) => (
                  <Fragment key={service.id}>
                    <Option
                      type="radio"
                      name="service"
                      value={service.id}
                      checked={service.id === serviceId}
                      title={service.name}
                      detail={serviceDetailText(service, format, t)}
                      price={priceText(servicePrice(service), format, t)}
                      testId={`option-${service.id}`}
                      onChange={() => {
                        onPick(service.id);
                      }}
                    />
                    {service.id === serviceId && (service.options ?? []).length > 0 ? (
                      <ServiceOptionsField service={service} optionIds={optionIds} onChange={onOptions} />
                    ) : null}
                  </Fragment>
                ))}
              </OptionList>
            </div>
            {searching || hidden === 0 ? null : (
              <button
                type="button"
                class="list-row see-more"
                data-testid={`see-more-${block.key}`}
                onClick={() => {
                  setOpen(new Set([...open, block.key]));
                }}
              >
                <span class="grow">{t('bk2.seeMore', { count: hidden, name: title })}</span>
              </button>
            )}
          </div>
        );
      })}
    </fieldset>
  );
}
