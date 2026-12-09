// D232 (W1): the language of a form link's first page, as the browser's own select: one tap opens the phone's native
// list (a wheel on an iPhone, a dialog on Android, a menu on a computer), with only the languages she offers, each in
// its own name. The choice is kept like the booking page's chooser (docs/07 section 7) and the whole page switches at
// once. With one language there is nothing to choose, so nothing shows.

import type { JSX } from 'preact';

import { setLanguage, useI18n } from '../i18n';
import { AUTONYMS, isLocaleId, type LocaleId } from '../lib/locales';
import { Icon } from './Icon';

export function LanguageSelect({ offered }: { readonly offered: readonly LocaleId[] }): JSX.Element | null {
  const { t, locale } = useI18n();
  if (offered.length < 2) return null;
  return (
    <label class="lang-select" data-testid="lang-select-row">
      <Icon name="globe" />
      <span class="sr-only">{t('lang.title')}</span>
      <select
        value={locale}
        data-testid="lang-select"
        onChange={(event) => {
          const id = event.currentTarget.value;
          if (isLocaleId(id)) void setLanguage(id, true);
        }}
      >
        {offered.map((id) => (
          <option key={id} value={id} lang={id}>
            {AUTONYMS[id]}
          </option>
        ))}
      </select>
    </label>
  );
}
