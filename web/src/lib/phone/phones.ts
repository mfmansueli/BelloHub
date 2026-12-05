// The page's one telephone engine. Screens use this; tests make their own with createPhoneLoader.

import { PHONE_INDEX } from '../../../phone-engine/generated/phoneIndex.generated';
import { callingCodeOfCountry } from './countries';
import { createPhoneLoader } from './loader';
import { fetchCodeData } from './phoneData';

const TIMEOUT_MS = 10_000;
/** After the step's own work: the next screen's chunk must not compete with what is being shown. */
const PRELOAD_DELAY_MS = 300;

export const phones = createPhoneLoader({
  importEngine: () => import('../../../phone-engine/src/engine'),
  fetchData: (code, again) => fetchCodeData(code, again),
  index: PHONE_INDEX,
  timeoutMs: TIMEOUT_MS,
});

/** Loads what the next step's phone field needs. Returns the cancel, for a step that is left at once. */
export function preloadPhones(country: string | null): () => void {
  const timer = setTimeout(() => {
    void phones.load(callingCodeOfCountry(country));
  }, PRELOAD_DELAY_MS);
  return () => {
    clearTimeout(timer);
  };
}
