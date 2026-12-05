import type { PublicProfile } from '../../api/types';
import { showsWith } from './addOnScope';
import { optionsReady } from './serviceOptions';
import { totals } from './summary';

export type RebookOfferState = 'ready' | 'guests' | 'offer';
type CurrentOffer = Pick<PublicProfile, 'services' | 'addOns'> &
  { readonly booking: Pick<PublicProfile['booking'], 'maxGuests'> };

/** The earlier visit's choice: its service, its options (D183) and its add-ons. */
export interface RebookChoice {
  readonly serviceId: string;
  readonly optionIds: readonly string[];
  readonly addOnIds: readonly string[];
}

/** Length of the earlier choice on her page today, or null when its service, options or add-ons are no longer offered. */
export function currentRebookMinutes(profile: CurrentOffer, choice: RebookChoice, guests: number): number | null {
  const service = profile.services.find((item) => item.id === choice.serviceId);
  if (service === undefined || new Set(choice.addOnIds).size !== choice.addOnIds.length) return null;
  // D183: the same options again, each still offered; a removed one means she chooses again.
  const options = choice.optionIds.map((id) => service.options?.find((option) => option.id === id));
  if (options.some((option) => option === undefined) || !optionsReady(service, choice.optionIds)) return null;
  const addOns = choice.addOnIds.map((id) => profile.addOns.find((item) => item.id === id));
  // D190: an add-on she has since limited to other services cannot come along; the client chooses again.
  if (addOns.some((item) => item === undefined || !showsWith(item, service))) return null;
  return totals(service, addOns.flatMap((item) => (item === undefined ? [] : [item])), guests,
    options.flatMap((option) => (option === undefined ? [] : [option]))).totalMinutes;
}

/** The exact previous offer must still be bookable; never silently drop guests, options or add-ons. */
export function rebookOfferState(profile: CurrentOffer, choice: RebookChoice, guests: number): RebookOfferState {
  if (!Number.isInteger(guests) || guests < 0 || guests > profile.booking.maxGuests) return 'guests';
  const minutes = currentRebookMinutes(profile, choice, guests);
  return minutes !== null && minutes <= 12 * 60 ? 'ready' : 'offer';
}
