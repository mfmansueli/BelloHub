// What a stored number must look like (decision B): plus, an assigned calling code, 7 to 15 ASCII digits. It needs no
// engine, and it only checks: a number that is not right is never repaired.

import { PHONE_INDEX } from '../../../phone-engine/generated/phoneIndex.generated';
import { hasCanonicalShape } from '../../../phone-engine/src/canonical';

const ASSIGNED: ReadonlySet<string> = new Set([...Object.keys(PHONE_INDEX.codes), ...PHONE_INDEX.nonGeographic]);

const isAssigned = (code: string): boolean => ASSIGNED.has(code);

export function isCanonicalPhone(text: string): boolean {
  return hasCanonicalShape(text, isAssigned);
}
