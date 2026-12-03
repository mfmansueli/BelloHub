// The one check of a phone field when its form is sent: first the number, then (only when the number is good) the
// confirmation, so there is never more than one phone error on the screen.

import type { Reason } from '../../../phone-engine/src/engine';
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

const sameAnswer = (a: PhoneCheck, b: PhoneCheck): boolean =>
  a.ok ? b.ok && a.e164 === b.e164 : !b.ok && a.field === b.field && a.reason === b.reason;

/**
 * The check of what is on the screen, also when it changes while the engine loads. A text that was only formatted
 * meanwhile keeps its answer; one that now means something else has none (null): the tap is dropped, so an older number
 * is never sent and an error is never shown for a text she is writing.
 */
export async function checkCurrentPhone(read: () => PhoneOnScreen, loader: Pick<PhoneLoader, 'parse' | 'same'> = phones): Promise<PhoneCheck | null> {
  const before = read();
  const first = await checkPhone(before.entry, before.confirm, loader);
  const after = read();
  if (sameScreen(before, after)) return first;
  const second = await checkPhone(after.entry, after.confirm, loader);
  return sameScreen(after, read()) && sameAnswer(first, second) ? second : null;
}
