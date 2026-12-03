// The country of a phone number: a searchable list in the page's own sheet (decision I, D156). The form and its keyboard
// stay where they are. Its rows exist only while it is open.

import type { JSX } from 'preact';
import { useState } from 'preact/hooks';

import { useI18n } from '../../i18n';
import { countryChoices, filterCountries, type CountryChoice } from '../../lib/phone/countries';
import { TextField } from '../Field';
import { Icon } from '../Icon';
import { Sheet } from '../Sheet';

interface Props {
  readonly open: boolean;
  readonly onClose: () => void;
  readonly country: string | null;
  /** The professional's country: first in the list. */
  readonly suggested: string | null;
  readonly onChoose: (country: string) => void;
  readonly testId: string;
}

export function CountrySheet({ open, onClose, country, suggested, onChoose, testId }: Props): JSX.Element {
  const { t } = useI18n();
  return (
    <Sheet open={open} onClose={onClose} title={t('bk5.phoneCountry')} testId={testId}>
      <CountryList country={country} suggested={suggested} onChoose={onChoose} testId={testId} />
    </Sheet>
  );
}

/** Apart from the sheet, so the search starts empty each time it opens. */
function CountryList({ country, suggested, onChoose, testId }: Omit<Props, 'open' | 'onClose'>): JSX.Element {
  const { t, locale } = useI18n();
  const [query, setQuery] = useState('');
  const shown = filterCountries(countryChoices(locale, suggested), query, locale);
  return (
    <div
      class="stack-sm mt-sm"
      onKeyDown={(event) => {
        // The sheet is inside the page's form: Enter in the search would send it.
        if (event.key === 'Enter' && event.target instanceof HTMLInputElement) event.preventDefault();
      }}
    >
      <TextField label={t('phone.search')} type="search" value={query} onInput={setQuery} autoComplete="off" testId={`${testId}-search`} />
      <p class="meta" role="status" data-testid={`${testId}-none`}>
        {shown.length === 0 ? t('phone.search.none') : ''}
      </p>
      <ul class="sheet-list country-list" data-testid={`${testId}-list`}>
        {shown.map((choice) => (
          <CountryRow key={choice.country} choice={choice} chosen={choice.country === country} onChoose={onChoose} testId={testId} />
        ))}
      </ul>
    </div>
  );
}

interface RowProps {
  readonly choice: CountryChoice;
  readonly chosen: boolean;
  readonly onChoose: (country: string) => void;
  readonly testId: string;
}

function CountryRow({ choice, chosen, onChoose, testId }: RowProps): JSX.Element {
  return (
    <li>
      <button
        type="button"
        class="sheet-row"
        aria-pressed={chosen ? 'true' : 'false'}
        data-testid={`${testId}-${choice.country}`}
        onClick={() => {
          onChoose(choice.country);
        }}
      >
        <bdi class="grow">{choice.name}</bdi>
        <span class="ltr tn">{`+${choice.callingCode}`}</span>
        {chosen ? <Icon name="check" /> : null}
      </button>
    </li>
  );
}
