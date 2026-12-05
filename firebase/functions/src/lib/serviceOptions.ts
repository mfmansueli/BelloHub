// Options inside a service (D183) as the server sees them: which options a booking uses, whether the choice is allowed,
// the composed name, the time and the price. A mirror of the iOS `ServiceOptionRules` and `VisitDuration`
// (BelloHub/Models/Business/ServiceOptionRules.swift, BelloHub/Models/Agenda/VisitDuration.swift), kept equal by the
// shared rules fixture (test/fixtures/rules.fixture.json, `serviceOptions`). The client never sends a length or a price:
// both come from what she published.

import { AppError } from './errors.js';

/** An option as she publishes it, in her order. */
export interface PublishedOption {
  id: string;
  name: string;
  minutes: number;
  price?: number;
}

/** What a service needs for its options. */
export interface OptionService {
  name: string;
  durationMinutes: number;
  options?: PublishedOption[] | undefined;
  optionChoice?: 'one' | 'oneOrMore' | undefined;
}

/** An option as a booking keeps it: a later edit of the service never rewrites a booked visit. */
export interface OptionSnapshot {
  id: string;
  name: string;
  minutes: number;
  price?: number;
}

export const NAME_SEPARATOR = ': ';
export const OPTION_SEPARATOR = ' + ';

export function hasOptions(service: OptionService): boolean {
  return (service.options ?? []).length > 0;
}

/** Whether `ids` is an allowed choice: none for a plain service; with options at least one, each its own, no repeats,
 *  and only one when she asks for one. */
export function isValidChoice(service: OptionService, ids: readonly string[]): boolean {
  const options = service.options ?? [];
  if (options.length === 0) return ids.length === 0;
  if (ids.length === 0 || new Set(ids).size !== ids.length) return false;
  if (!ids.every((id) => options.some((option) => option.id === id))) return false;
  return (service.optionChoice ?? 'one') === 'oneOrMore' || ids.length === 1;
}

/** The chosen options in her order, or `INVALID_ARGUMENT` (field `optionIds`) when the choice is not allowed. */
export function chosenOptions(service: OptionService, ids: readonly string[] | undefined): OptionSnapshot[] {
  const wanted = ids ?? [];
  if (!isValidChoice(service, wanted)) throw new AppError('INVALID_ARGUMENT', { fields: ['optionIds'] });
  return (service.options ?? [])
    .filter((option) => wanted.includes(option.id))
    .map((option) => ({ id: option.id, name: option.name, minutes: option.minutes, ...(option.price !== undefined ? { price: option.price } : {}) }));
}

/** "Laser hair removal: Underarm + Upper lip", or the service name alone. */
export function composedName(serviceName: string, optionNames: readonly string[]): string {
  return optionNames.length === 0 ? serviceName : serviceName + NAME_SEPARATOR + optionNames.join(OPTION_SEPARATOR);
}

/** One person's minutes: the chosen options added up, or the service's own minutes without options. */
export function serviceMinutesOf(serviceMinutes: number, optionMinutes: readonly number[]): number {
  return optionMinutes.length === 0
    ? Math.max(serviceMinutes, 0)
    : optionMinutes.reduce((sum, minutes) => sum + Math.max(minutes, 0), 0);
}

/** The shortest visit a service can be booked as (D56 part 3): its shortest option, or its own minutes. */
export function shortestMinutes(service: OptionService): number {
  const options = service.options ?? [];
  return options.length === 0 ? Math.max(service.durationMinutes, 0) : Math.min(...options.map((option) => Math.max(option.minutes, 0)));
}

/** One person's price before the display rule: the chosen options' prices added up (undefined when none has one), or
 *  `ownPrice` for a plain service. */
export function optionsPrice(options: readonly OptionSnapshot[], ownPrice: number | undefined): number | undefined {
  if (options.length === 0) return ownPrice;
  const amounts = options.flatMap((option) => (option.price === undefined ? [] : [option.price]));
  return amounts.length === 0 ? undefined : Math.round(amounts.reduce((sum, amount) => sum + amount, 0) * 100) / 100;
}
