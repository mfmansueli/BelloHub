// The one check of a phone field when its form is sent: first the number, then (only when the number is good) the
// confirmation, so there is never more than one phone error on the screen.

import type { Reason } from '../../../phone-engine/src/engine';
import { callingCodeOfCountry } from './countries';
import { samePhoneEntry, type PhoneEntry } from './entry';
import type { PhoneLoader } from './loader';
import { phones } from './phones';

export interface PhoneAccepted {
  readonly ok: true;
  readonly e164: string;
  /** The country the number was read with. */
  readonly country: string | null;
}

export interface PhoneRefused {
  readonly ok: false;
  readonly field: 'phone' | 'confirm';
  readonly reason: Reason | 'different';
  readonly callingCode?: string;
}

export type PhoneCheck = PhoneAccepted | PhoneRefused;

/** `confirm`: the second field's text, or null for a form that has none. */
export async function checkPhone(entry: PhoneEntry, confirm: string | null, loader: Pick<PhoneLoader, 'parse' | 'same'> = phones): Promise<PhoneCheck> {
  const read = await loader.parse(entry.text, entry.country, 'client');
  if (!read.ok) {
    return { ok: false, field: 'phone', reason: read.reason, ...(read.callingCode === undefined ? {} : { callingCode: read.callingCode }) };
  }
  // With the engine, the field shows the country of a foreign number after 00. When it could not load until now, the
  // field still shows another one, and what is sent must be what is shown: she is asked for the plus.
  const shown = callingCodeOfCountry(entry.country);
  if (!/^[^0-9]*[+＋]/.test(entry.text) && shown !== null && shown !== read.callingCode) {
    return { ok: false, field: 'phone', reason: 'ambiguousPrefix' };
  }
  if (confirm !== null) {
    const same = await loader.same(entry.text, entry.country, confirm, entry.country, 'client');
    if (same === null) return { ok: false, field: 'phone', reason: 'engineUnavailable' };
    if (same !== 'same') return { ok: false, field: 'confirm', reason: 'different' };
  }
  return { ok: true, e164: read.e164, country: read.country };
}

export interface PhoneOnScreen {
  readonly entry: PhoneEntry;
  readonly confirm: string | null;
}

const sameScreen = (a: PhoneOnScreen, b: PhoneOnScreen): boolean => samePhoneEntry(a.entry, b.entry) && a.confirm === b.confirm;

/**
 * The check of what is on the screen. When it changes while the engine loads, the new text is checked instead: an older
 * number is never sent, and a tap always has an answer. It ends, because each turn takes a change made by a person.
 */
export async function checkCurrentPhone(read: () => PhoneOnScreen, loader: Pick<PhoneLoader, 'parse' | 'same'> = phones): Promise<PhoneCheck> {
  for (;;) {
    const before = read();
    const answer = await checkPhone(before.entry, before.confirm, loader);
    if (sameScreen(before, read())) return answer;
  }
}
