// The one owner of the words for a phone that is refused (plan-review.md section 3). The number itself is never quoted.

import type { Translate } from '../../i18n';
import { callingCodeOfCountry, countryNames } from './countries';
import type { PhoneRefused } from './checkPhone';

/** `country`: the one in the control, named only when the number was read with it. */
export function phoneErrorText(t: Translate, locale: string, refused: PhoneRefused, country: string | null): string {
  switch (refused.reason) {
    case 'different':
      return t('bk5.err.phoneMismatch');
    case 'empty':
      return t('phone.err.empty');
    case 'incomplete':
    case 'tooShort':
      return t('phone.err.incomplete');
    case 'tooLong':
    case 'inputTooLong':
      return t('phone.err.tooLong');
    case 'unknownCallingCode':
    case 'nonGeographic':
      return t('phone.err.unknownCode');
    case 'noCountry':
      return t('phone.err.noCountry');
    case 'ambiguousPrefix':
      return t('phone.err.prefix');
    case 'extension':
    case 'unsupportedText':
    case 'multiplePlus':
    case 'multipleNumbers':
      return t('phone.err.extra');
    case 'invalidForCountry': {
      const code = callingCodeOfCountry(country);
      if (country === null || (refused.callingCode !== undefined && refused.callingCode !== code)) return t('phone.err.notUsedAny');
      return t('phone.err.notUsed', { country: countryNames(locale)(country) });
    }
    case 'notAContactType':
      return t('phone.err.kind');
    case 'needsData':
    case 'engineUnavailable':
      return t('phone.err.unavailable');
  }
}
