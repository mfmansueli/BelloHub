// D236, "Remember on this device": off unless she ticks it on Bk-2. Then the address of her home visit is kept in this
// browser's localStorage (lib/storage.ts says what may be stored), so the next booking on any page fills it in. Unticking
// it, or leaving it unticked on a later booking, forgets it at once. Nothing else about her is kept with it.

import { EMPTY_ADDRESS, isEmptyAddress, parseAddress, type HomeAddress } from '../app/booking/homeAddress';
import { STORAGE_KEYS, readLocal, removeLocal, writeLocal } from './storage';

export function rememberedAddress(): HomeAddress | null {
  const text = readLocal(STORAGE_KEYS.homeAddress);
  if (text === null) return null;
  try {
    const address = parseAddress(JSON.parse(text));
    return isEmptyAddress(address) ? null : address;
  } catch {
    return null;
  }
}

/** Keeps it when she asked for it, forgets it otherwise. */
export function keepAddress(address: HomeAddress, remember: boolean): void {
  if (remember && !isEmptyAddress(address)) writeLocal(STORAGE_KEYS.homeAddress, JSON.stringify({ ...EMPTY_ADDRESS, ...address }));
  else removeLocal(STORAGE_KEYS.homeAddress);
}
