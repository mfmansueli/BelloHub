// D236, Bk-2: the address of a home visit, asked when her page offers home visits (every booking on a home-visits-only
// page, on a `both` page when she chose "At your home"). The fields follow her business country (a neighbourhood
// where addresses use one, a postal code where the country has one), only their shape is checked, and an address
// that may be outside her area gets a gentle note once she leaves the city field: it never stops the booking.
// The words are a part of the catalog loaded with this screen (i18n `usePart`): most pages never show them.

import type { JSX } from 'preact';
import { useState } from 'preact/hooks';

import type { ProfessionalLite } from '../../api/types';
import { ADDRESS_MAX, addressFormat, mayBeOutsideArea, postalRequired, type AddressField, type AddressProblem, type HomeAddress } from '../../app/booking/homeAddress';
import { Option, OptionList } from '../../components/Choices';
import { StatusLine } from '../../components/Feedback';
import { TextField } from '../../components/Field';
import { usePart } from '../../i18n';

interface HomeAddressFieldsProps {
  readonly profile: Pick<ProfessionalLite, 'firstName' | 'regionCode' | 'city' | 'serviceArea'>;
  readonly address: HomeAddress;
  readonly remember: boolean;
  /** Shown once she tried to continue; empty while she has not. */
  readonly problems: Partial<Record<AddressField, AddressProblem>>;
  readonly onChange: (address: HomeAddress, remember: boolean) => void;
  /** "Remember on this device": on Bk-2, not when an address changes with a new time. */
  readonly showRemember?: boolean;
}

/** The DOM id of a field, so the screen can move focus to the first one to fix. */
export const addressFieldId = (field: AddressField): string => `address-${field}`;

const AUTOCOMPLETE: Readonly<Record<AddressField, string>> = {
  street: 'address-line1',
  extra: 'address-line2',
  area: 'address-level3',
  city: 'address-level2',
  postal: 'postal-code',
  directions: 'off',
};

export function HomeAddressFields({ profile, address, remember, problems, onChange, showRemember = true }: HomeAddressFieldsProps): JSX.Element {
  const t = usePart('home');
  const [cityLeft, setCityLeft] = useState(address.city.trim() !== '');
  const format = addressFormat(profile.regionCode);
  if (t === null) return <div class="skeleton skeleton-block" aria-busy="true" data-testid="address-loading" />;

  const field = (name: AddressField, label: string, optional: boolean, onBlur?: () => void): JSX.Element => {
    const problem = problems[name];
    return (
      <TextField
        id={addressFieldId(name)}
        label={label}
        value={address[name]}
        onInput={(value) => {
          onChange({ ...address, [name]: value }, remember);
        }}
        autoComplete={AUTOCOMPLETE[name]}
        optional={optional}
        error={problem === undefined ? undefined : t(problem === 'required' ? 'addr.required' : 'addr.postalInvalid')}
        maxLength={ADDRESS_MAX[name]}
        testId={addressFieldId(name)}
        {...(onBlur === undefined ? {} : { onBlur })}
      />
    );
  };
  const outside = cityLeft && mayBeOutsideArea(address, profile);

  return (
    <div class="stack-sm" role="group" aria-labelledby="address-title" data-testid="address-fields">
      <h3 id="address-title" class="strong">
        {t('addr.title')}
      </h3>
      {field('street', t('addr.street'), false)}
      {field('extra', t('addr.extra'), true)}
      {format.area ? field('area', t('addr.area'), true) : null}
      {field('city', t('addr.city'), false, () => {
        setCityLeft(true);
      })}
      {format.postal === null ? null : field('postal', t('addr.postal'), !postalRequired(profile.regionCode))}
      {field('directions', t('addr.notes'), true)}
      {outside ? (
        <StatusLine icon="info" testId="address-outside">
          {t('addr.outside', { name: profile.firstName })}
        </StatusLine>
      ) : null}
      <StatusLine icon="lock" testId="address-sealed">
        {t('addr.sealed', { name: profile.firstName })}
      </StatusLine>
      {showRemember ? (
        <OptionList>
          <Option
            type="checkbox"
            name="remember-address"
            value="remember"
            checked={remember}
            title={t('addr.remember')}
            testId="address-remember"
            onChange={(on) => {
              onChange(address, on);
            }}
          />
        </OptionList>
      ) : null}
    </div>
  );
}
