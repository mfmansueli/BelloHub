// What the draft has chosen, read against her page: the service, its options (D183), the add-ons that go with it
// (D190), the totals and the name the booking will carry. One reading for every step, so they never disagree.

import type { PublicAddOn, PublicProfile, PublicService, PublicServiceOption } from '../../api/types';
import { addOnsFor } from './addOnScope';
import { selectedOptions } from './serviceOptions';
import { composedName, selectedAddOns, totals, type Totals } from './summary';

export interface DraftChoice {
  readonly service: PublicService;
  readonly options: readonly PublicServiceOption[];
  readonly addOns: readonly PublicAddOn[];
  readonly totals: Totals;
  /** "Laser hair removal: Underarm + Upper lip"; the service's own name without options. */
  readonly name: string;
}

export function draftChoice(
  profile: Pick<PublicProfile, 'services' | 'addOns'>,
  draft: { readonly serviceId: string | null; readonly optionIds: readonly string[]; readonly addOnIds: readonly string[]; readonly guests: number },
): DraftChoice | null {
  const service = profile.services.find((candidate) => candidate.id === draft.serviceId);
  if (service === undefined) return null;
  const options = selectedOptions(service, draft.optionIds);
  const addOns = selectedAddOns(addOnsFor(service, profile.addOns), draft.addOnIds);
  return { service, options, addOns, totals: totals(service, addOns, draft.guests, options), name: composedName(service, options) };
}
