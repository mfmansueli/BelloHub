// The countries of the control (decision I): the engine's own list, named by the browser once per language.

import { afterEach, describe, expect, it, vi } from 'vitest';

import { fullEngine } from '../../phone-engine/test/load';
import { callingCodeOfCountry, countryChoices, countryNames, filterCountries, PHONE_COUNTRIES, toPhoneCountry } from '../../src/lib/phone/countries';
import { REGION_PRESETS } from '../../src/lib/regions.generated';

afterEach(() => {
  vi.restoreAllMocks();
});

describe('the phone countries', () => {
  it('are exactly the ones of the engine, with the same codes', () => {
    expect(PHONE_COUNTRIES).toEqual(fullEngine().countries());
    expect(PHONE_COUNTRIES).toHaveLength(245);
  });

  it('have the calling code of every business region', () => {
    for (const preset of REGION_PRESETS) expect(callingCodeOfCountry(preset.code), preset.code).toBe(preset.callingCode);
  });

  it('a code that is not in the list is no country, never another one', () => {
    for (const value of ['ZZ', 'br', '', 'AN', 'constructor', null, undefined, 55]) expect(toPhoneCountry(value), String(value)).toBeNull();
    expect(toPhoneCountry('XK')).toBe('XK');
    expect(callingCodeOfCountry(null)).toBeNull();
    expect(callingCodeOfCountry('ZZ')).toBeNull();
  });

  it('are named in the language of the page, by one Intl.DisplayNames per language', () => {
    const real = Intl.DisplayNames;
    const made = vi.fn();
    vi.spyOn(Intl, 'DisplayNames').mockImplementation(function (...args: ConstructorParameters<typeof Intl.DisplayNames>) {
      made(args[0]);
      return new real(...args);
    });
    expect(countryNames('pt-BR')('BR')).toBe('Brasil');
    countryChoices('pt-BR', 'BR');
    countryChoices('pt-BR', 'PT');
    filterCountries(countryChoices('pt-BR', 'BR'), 'por', 'pt-BR');
    expect(made).toHaveBeenCalledTimes(1);
    expect(countryNames('ar')('BR')).toBe(new real(['ar'], { type: 'region' }).of('BR'));
    expect(countryNames('en')('ZZ')).not.toBe('');
  });

  it('show the suggested country first, then the others by name, each once', () => {
    const list = countryChoices('en', 'PT');
    expect(list[0]).toMatchObject({ country: 'PT', callingCode: '351', name: 'Portugal' });
    expect(list).toHaveLength(245);
    const rest = list.slice(1).map((choice) => choice.name);
    expect(rest).toEqual([...rest].sort(new Intl.Collator('en').compare));
    expect(countryChoices('en', null)).toHaveLength(245);
  });

  it('are found by name with or without accents, by code, with or without the plus, in any digits', () => {
    const codes = (query: string, locale = 'pt-BR'): readonly string[] => filterCountries(countryChoices(locale, null), query, locale).map((choice) => choice.country);
    expect(codes('japao')).toEqual(['JP']);
    expect(codes('Japão')).toEqual(['JP']);
    expect(codes('+55')).toEqual(['BR']);
    expect(codes('55')[0]).toBe('BR');
    expect(codes('٥٥')).toContain('BR');
    expect(codes('البرازيل', 'ar')).toEqual(['BR']);
    expect(codes('no such place')).toEqual([]);
    expect(codes('  ')).toHaveLength(245);
    expect(codes('+1')).toContain('CA');
  });
});
