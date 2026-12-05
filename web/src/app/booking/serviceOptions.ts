// D183: the options inside a service (an area, a length). The client picks one, or one or more when the service says
// so. The page names options by id; the server works out the name, length and price again and refuses a bad choice.

import type { PublicService, PublicServiceOption } from '../../api/types';

export function hasOptions(service: PublicService): boolean {
  return (service.options ?? []).length > 0;
}

/** Whether the client may pick several options of this service. */
export function picksSeveral(service: PublicService): boolean {
  return service.optionChoice === 'oneOrMore';
}

/** The chosen options that still exist, in her order. An id she has since removed is dropped. */
export function selectedOptions(service: PublicService | undefined, ids: readonly string[]): PublicServiceOption[] {
  if (service === undefined) return [];
  return (service.options ?? []).filter((option) => ids.includes(option.id));
}

/** Whether the choice can be booked: nothing to pick without options; one (or more, when allowed) with them. */
export function optionsReady(service: PublicService, ids: readonly string[]): boolean {
  if (!hasOptions(service)) return true;
  const chosen = selectedOptions(service, ids);
  return chosen.length > 0 && (picksSeveral(service) || chosen.length === 1);
}

/** The next choice after the client taps an option: a radio replaces, a checkbox adds or removes. */
export function toggleOption(service: PublicService, ids: readonly string[], optionId: string, on: boolean): string[] {
  const current = selectedOptions(service, ids).map((option) => option.id);
  if (!picksSeveral(service)) return on ? [optionId] : current.filter((id) => id !== optionId);
  return on ? [...current.filter((id) => id !== optionId), optionId] : current.filter((id) => id !== optionId);
}

/** What the search of the choice screen reads of a service: its name and its options' names (D183). */
export function serviceSearchText(service: PublicService): string {
  return [service.name, ...(service.options ?? []).map((option) => option.name)].join(' ');
}

/** What a service row says under its name. */
export type ServiceDetail =
  | { readonly kind: 'minutes'; readonly minutes: number }
  | { readonly kind: 'twoOptions'; readonly first: string; readonly second: string }
  | { readonly kind: 'options'; readonly count: number }
  | { readonly kind: 'package'; readonly sessions: number; readonly intervalWeeks: number; readonly minutes: number };

export function serviceDetail(service: PublicService): ServiceDetail {
  if (service.kind === 'package' && service.package !== undefined) {
    return { kind: 'package', sessions: service.package.sessions, intervalWeeks: service.package.intervalWeeks, minutes: service.durationMinutes };
  }
  const options = service.options ?? [];
  const [first, second] = options;
  if (options.length === 2 && first !== undefined && second !== undefined) return { kind: 'twoOptions', first: first.name, second: second.name };
  if (options.length > 2) return { kind: 'options', count: options.length };
  return { kind: 'minutes', minutes: service.durationMinutes };
}
