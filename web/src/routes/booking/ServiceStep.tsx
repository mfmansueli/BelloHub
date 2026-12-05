// Bk-2: choose a service and the extras that add time (D19). Guests are chosen here too, not on the details
// screen as in the prototype, because they add time and the times offered on the next screen depend on the total.

import type { JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import type { PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { navigate, slugRoute } from '../../app/router';
import { useBooking } from '../../app/booking/store';
import { priceText } from '../../app/booking/priceText';
import { selectedAddOns, servicePrice, totals } from '../../app/booking/summary';
import { addOnsFor } from '../../app/booking/addOnScope';
import { prefetchChoice, prefetchSlots } from '../../app/booking/slotsPrefetch';
import { FLOW_STEPS } from '../../app/booking/machine';
import { homeNoteKey, mentionsHomeVisits, offersWhereChoice } from '../../app/booking/where';
import { Button } from '../../components/Button';
import { Option, OptionList, Segmented } from '../../components/Choices';
import { TextField } from '../../components/Field';
import { Screen, TopBar, Title, useDocumentTitle } from '../../components/Layout';
import { Notice, StatusLine } from '../../components/Feedback';
import { useI18n } from '../../i18n';
import { filterChoices, SEARCH_THRESHOLD } from '../../lib/choiceSearch';

export function ServiceStep({ profile }: { profile: PublicProfile }): JSX.Element {
  const { t, locale } = useI18n();
  const format = useFormatter();
  const [state, dispatch] = useBooking(profile.slug, profile.regionCode);
  const [missing, setMissing] = useState(false);
  const [query, setQuery] = useState('');
  // A long catalog gets a search field, as the app's lists do from eight options (D108); the chosen service stays chosen.
  const searchable = profile.services.length >= SEARCH_THRESHOLD;
  const shownServices = searchable ? filterChoices(profile.services, query, (candidate) => candidate.name, locale) : profile.services;
  useDocumentTitle(t('bk2.title'));

  const { draft } = state;
  const service = profile.services.find((candidate) => candidate.id === draft.serviceId);
  // D190: only the add-ons that go with this service; a stored choice that does not is dropped.
  const offeredAddOns = addOnsFor(service, profile.addOns);
  const chosenAddOns = selectedAddOns(offeredAddOns, draft.addOnIds);
  const chosenIds = chosenAddOns.map((addOn) => addOn.id);
  const summary = service === undefined ? null : totals(service, chosenAddOns, draft.guests);
  const maxGuests = profile.booking.maxGuests;

  // Ask for the next screen's free times now, while she reads the add-ons: a cold server takes seconds to answer, and
  // the month should not wait for it (slotsPrefetch.ts). A change of add-ons or guests asks for its own answer.
  const addOnKey = draft.addOnIds.join(',');
  useEffect(() => {
    const choice = prefetchChoice(profile, draft);
    if (choice !== null) prefetchSlots(profile, choice, draft);
    // The request depends on exactly these values.
  }, [draft.serviceId, addOnKey, draft.guests, draft.startsAt]);

  const bar = (
    <>
      <div class="bar-note" aria-live="polite" data-testid="summary">
        {service === undefined ? (
          <span>{t('bk2.pick')}</span>
        ) : (
          <>
            <b class="strong">
              <bdi>{service.name}</bdi>
              {chosenAddOns.length > 0 ? <> + <bdi>{format.list(chosenAddOns.map((addOn) => addOn.name))}</bdi></> : null}
            </b>
            <br />
            {[format.minutes(summary?.totalMinutes ?? 0), priceText(summary?.price ?? null, format, t)].filter(Boolean).join(' · ')}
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
          dispatch({ type: 'chooseService', serviceId: service.id, addOnIds: chosenIds });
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

      <fieldset>
        <legend class="sr-only">{t('bk2.title')}</legend>
        {shownServices.length === 0 ? (
          <p class="meta" role="status" data-testid="service-no-match">
            {t('bk2.noMatch', { query: query.trim() })}
          </p>
        ) : (
          <OptionList>
            {shownServices.map((candidate) => (
              <Option
                key={candidate.id}
                type="radio"
                name="service"
                value={candidate.id}
                checked={candidate.id === draft.serviceId}
                title={candidate.name}
                detail={format.minutes(candidate.durationMinutes)}
                price={priceText(servicePrice(candidate), format, t)}
                testId={`option-${candidate.id}`}
                onChange={() => {
                  dispatch({ type: 'preselect', serviceId: candidate.id });
                  setMissing(false);
                }}
              />
            ))}
          </OptionList>
        )}
      </fieldset>

      {/* D62-12: a patch test is information, never a block; she arranges it with the client. */}
      {((hours) =>
        hours === undefined ? null : (
          <StatusLine icon="info" testId="patch-test">
            {t('bk2.patchTest', { name: profile.firstName, hours: format.hours(hours) })}
          </StatusLine>
        ))(profile.services.find((candidate) => candidate.id === draft.serviceId)?.patchTestHoursBefore)}

      {/* D116: "Where?" only on a page that offers both; a home-visits-only page just says how the address is asked. */}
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
              describedBy="where-note"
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
          <div class="mt-sm">
            <StatusLine icon="info" testId="where-note" id="where-note">
              {t(homeNoteKey(profile), { name: profile.firstName })}
            </StatusLine>
          </div>
        </section>
      ) : mentionsHomeVisits(profile) ? (
        <StatusLine icon="house" testId="where-note">
          {t(homeNoteKey(profile), { name: profile.firstName })}
        </StatusLine>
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
