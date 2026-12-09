// Bk-2: choose a service and the extras that add time (D19). Guests are chosen here too, not on the details
// screen as in the prototype, because they add time and the times offered on the next screen depend on the total.
// Services come in blocks by category (D182); a service with options opens them under it (D183); a package says that
// the client books its first session now (D184).

import type { JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import type { PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { navigate, slugRoute } from '../../app/router';
import { useBooking } from '../../app/booking/store';
import { priceText } from '../../app/booking/priceText';
import { selectedAddOns } from '../../app/booking/summary';
import { addOnsFor } from '../../app/booking/addOnScope';
import { draftChoice } from '../../app/booking/choice';
import { takeCategoryFocus } from '../../app/booking/categoryFocus';
import { optionsReady } from '../../app/booking/serviceOptions';
import { prefetchChoice, prefetchSlots } from '../../app/booking/slotsPrefetch';
import { FLOW_STEPS } from '../../app/booking/machine';
import { mentionsHomeVisits, offersWhereChoice } from '../../app/booking/where';
import { addressProblems, isEmptyAddress, needsAddress, ADDRESS_FIELDS } from '../../app/booking/homeAddress';
import { keepAddress, rememberedAddress } from '../../lib/rememberedAddress';
import { addressFieldId, HomeAddressFields } from './HomeAddressFields';
import { Button } from '../../components/Button';
import { Option, OptionList, Segmented } from '../../components/Choices';
import { TextField } from '../../components/Field';
import { Screen, TopBar, Title, useDocumentTitle } from '../../components/Layout';
import { Notice, StatusLine } from '../../components/Feedback';
import { useI18n } from '../../i18n';
import { SEARCH_THRESHOLD } from '../../lib/choiceSearch';
import { ServiceChoices } from './ServiceChoices';

export function ServiceStep({ profile }: { profile: PublicProfile }): JSX.Element {
  const { t } = useI18n();
  const format = useFormatter();
  const [state, dispatch] = useBooking(profile.slug, profile.regionCode);
  const [missing, setMissing] = useState(false);
  const [optionMissing, setOptionMissing] = useState(false);
  const [query, setQuery] = useState('');
  // D236: the address's problems show once she tried to continue, and update as she fixes them.
  const [addressChecked, setAddressChecked] = useState(false);
  const [focusKey] = useState(() => takeCategoryFocus(profile.slug));
  // A long catalog gets a search field, as the app's lists do from eight options (D108); the chosen service stays chosen.
  const searchable = profile.services.length >= SEARCH_THRESHOLD;
  useDocumentTitle(t('bk2.title'));

  const { draft } = state;
  const chosen = draftChoice(profile, draft);
  const service = chosen?.service;
  // D190: only the add-ons that go with this service; a stored choice that does not is dropped.
  const offeredAddOns = addOnsFor(service, profile.addOns);
  const chosenAddOns = selectedAddOns(offeredAddOns, draft.addOnIds);
  const chosenIds = chosenAddOns.map((addOn) => addOn.id);
  const chosenOptionIds = chosen?.options.map((option) => option.id) ?? [];
  const summary = chosen?.totals ?? null;
  const ready = service !== undefined && optionsReady(service, draft.optionIds);
  const maxGuests = profile.booking.maxGuests;
  const asksAddress = needsAddress(profile, draft.atClientHome);
  const problems = asksAddress ? addressProblems(draft.address, profile.regionCode) : {};
  const shownProblems = addressChecked ? problems : {};

  // D236: an address she asked this device to remember fills the fields of a page with home visits.
  useEffect(() => {
    if (!mentionsHomeVisits(profile) || !isEmptyAddress(draft.address)) return;
    const remembered = rememberedAddress();
    if (remembered !== null) dispatch({ type: 'setAddress', address: remembered, remember: true });
  }, []);

  // Ask for the next screen's free times now, while she reads the add-ons: a cold server takes seconds to answer, and
  // the month should not wait for it (slotsPrefetch.ts). A change of options, add-ons or guests asks for its own answer.
  const addOnKey = draft.addOnIds.join(',');
  const optionKey = draft.optionIds.join(',');
  useEffect(() => {
    const choice = prefetchChoice(profile, draft);
    if (choice !== null) prefetchSlots(profile, choice, draft);
    // The request depends on exactly these values.
  }, [draft.serviceId, optionKey, addOnKey, draft.guests, draft.startsAt]);

  // A package's bar says it is its first session; any other service says its time and price.
  const meta =
    service?.kind === 'package' && service.package !== undefined
      ? [t('bk2.package.firstOf', { count: service.package.sessions }), format.minutes(summary?.totalMinutes ?? 0)]
      : [format.minutes(summary?.totalMinutes ?? 0), priceText(summary?.price ?? null, format, t)];

  const addressFields = (
    <HomeAddressFields
      profile={profile}
      address={draft.address}
      remember={draft.rememberAddress}
      problems={shownProblems}
      onChange={(address, remember) => {
        dispatch({ type: 'setAddress', address, remember });
      }}
    />
  );

  const bar = (
    <>
      <div class="bar-note" aria-live="polite" data-testid="summary">
        {chosen === null ? (
          <span>{t('bk2.pick')}</span>
        ) : (
          <>
            <b class="strong">
              <bdi>{chosen.name}</bdi>
              {chosenAddOns.length > 0 ? <> + <bdi>{format.list(chosenAddOns.map((addOn) => addOn.name))}</bdi></> : null}
            </b>
            <br />
            {meta.filter(Boolean).join(' · ')}
          </>
        )}
      </div>
      <Button
        disabled={service === undefined}
        testId="continue"
        onDisabledPress={() => { setMissing(true); }}
        onClick={() => {
          if (service === undefined) {
            setMissing(true);
            return;
          }
          if (!ready) {
            setOptionMissing(true);
            return;
          }
          if (asksAddress) {
            const first = ADDRESS_FIELDS.find((field) => problems[field] !== undefined);
            if (first !== undefined) {
              setAddressChecked(true);
              document.getElementById(addressFieldId(first))?.focus();
              return;
            }
            keepAddress(draft.address, draft.rememberAddress);
          }
          dispatch({ type: 'chooseService', serviceId: service.id, optionIds: chosenOptionIds, addOnIds: chosenIds });
          navigate(slugRoute(profile.slug, 'time'));
        }}
      >
        {t('common.continue')}
      </Button>
    </>
  );

  return (
    <Screen top={<TopBar back={slugRoute(profile.slug)} step={{ current: 1, total: FLOW_STEPS }} />} bar={bar}>
      <div>
        <Title>{t('bk2.title')}</Title>
        <p class="lead">{t('bk2.with', { name: profile.displayName })}</p>
      </div>

      {missing && service === undefined ? (
        <Notice kind="warning" icon="alert" live="assertive" testId="service-missing">
          {t('bk2.pickError')}
        </Notice>
      ) : null}

      {searchable ? (
        <TextField label={t('bk2.search')} type="search" value={query} onInput={setQuery} autoComplete="off" testId="service-search" />
      ) : null}

      {optionMissing && service !== undefined && !ready ? (
        <Notice kind="warning" icon="alert" live="assertive" testId="option-missing">
          {t('bk2.optionError')}
        </Notice>
      ) : null}

      <ServiceChoices
        profile={profile}
        serviceId={draft.serviceId}
        optionIds={draft.optionIds}
        query={query}
        focusKey={focusKey}
        onPick={(serviceId) => {
          dispatch({ type: 'preselect', serviceId });
          setMissing(false);
          setOptionMissing(false);
        }}
        onOptions={(optionIds) => {
          dispatch({ type: 'setOptions', optionIds });
          setOptionMissing(false);
        }}
      />

      {/* D184: a package is information only; the client books its first session and plans the rest with her. */}
      {service?.kind === 'package' ? (
        <StatusLine icon="info" testId="package-note">
          {t('bk2.package.first', { name: profile.firstName })}
        </StatusLine>
      ) : null}

      {/* D62-12: a patch test is information, never a block; she arranges it with the client. */}
      {((hours) =>
        hours === undefined ? null : (
          <StatusLine icon="info" testId="patch-test">
            {t('bk2.patchTest', { name: profile.firstName, hours: format.hours(hours) })}
          </StatusLine>
        ))(service?.patchTestHoursBefore)}

      {/* D116: "Where?" only on a page that offers both; a home-visits-only page says the visit is at her home. D236: the
          address of a home visit is asked here, sealed and sent once the booking exists. */}
      {offersWhereChoice(profile) ? (
        <section aria-labelledby="where-title" data-testid="where-choice">
          <h2 id="where-title" class="section">
            {t('where.title')}
          </h2>
          <div class="mt-md">
            <Segmented
              name="where"
              legend={t('where.title')}
              labelledBy="where-title"
              value={draft.atClientHome ? 'home' : 'studio'}
              options={[
                { value: 'studio', label: t('where.studio') },
                { value: 'home', label: t('where.home') },
              ]}
              onChange={(value) => {
                dispatch({ type: 'setWhere', atClientHome: value === 'home' });
              }}
              testId="where"
            />
          </div>
          {asksAddress ? <div class="mt-md">{addressFields}</div> : null}
        </section>
      ) : mentionsHomeVisits(profile) ? (
        <section aria-labelledby="where-title" data-testid="where-home-only">
          <h2 id="where-title" class="section">
            {t('where.title')}
          </h2>
          <div class="mt-sm">
            <StatusLine icon="house" testId="where-note">
              {t('where.home')}
            </StatusLine>
          </div>
          <div class="mt-md">{addressFields}</div>
        </section>
      ) : null}

      {offeredAddOns.length === 0 ? null : (
        <fieldset>
          <legend class="section">{t('bk2.addOns')}</legend>
          <p class="lead mt-sm">{t('bk2.addOnsHint')}</p>
          <div class="mt-md">
            <OptionList>
              {offeredAddOns.map((addOn) => (
                <Option
                  key={addOn.id}
                  type="checkbox"
                  name="addon"
                  value={addOn.id}
                  checked={chosenIds.includes(addOn.id)}
                  title={addOn.name}
                  detail={`+${format.minutes(addOn.minutes)}`}
                  price={addOn.priceText}
                  testId={`addon-${addOn.id}`}
                  onChange={(on) => {
                    const next = on ? [...chosenIds, addOn.id] : chosenIds.filter((id) => id !== addOn.id);
                    dispatch({ type: 'setAddOns', addOnIds: next });
                  }}
                />
              ))}
            </OptionList>
          </div>
        </fieldset>
      )}

      {maxGuests === 0 ? null : (
        <fieldset>
          <legend class="section">{t('bk2.guests.title')}</legend>
          <p class="lead mt-sm">{t('bk2.guests.hint', { name: profile.firstName })}</p>
          {/* Two or three short peers: segmented, as in the app (D108/D109). */}
          <div class="mt-md">
            <Segmented
              name="guests"
              legend={t('bk2.guests.title')}
              value={String(draft.guests)}
              options={[0, 1, 2].filter((count) => count <= maxGuests).map((count) => ({
                value: String(count),
                label: count === 0 ? t('bk2.guests.none') : t('bk2.guests.plus', { count }),
              }))}
              onChange={(value) => {
                dispatch({ type: 'setGuests', guests: Number(value) });
              }}
              testId="guests"
            />
          </div>
        </fieldset>
      )}
    </Screen>
  );
}
