// The data file of one calling code, from our own site only. The address holds the calling code and the data version;
// nothing that was typed is ever sent.

import { PHONE_DATA_PATH } from '../../../phone-engine/generated/phoneIndex.generated';
import type { CodeData } from '../../../phone-engine/src/engine';
import { pageLeave } from '../pageLeave';

/** `again`: the last try failed, so the browser's own copy is not trusted. */
export async function fetchCodeData(code: string, again: boolean, fetchImpl: typeof fetch = fetch): Promise<unknown> {
  const leaving = pageLeave();
  if (leaving !== null) await leaving;
  const response = await fetchImpl(`${PHONE_DATA_PATH}${code}.json`, {
    credentials: 'omit',
    referrerPolicy: 'no-referrer',
    cache: again ? 'reload' : 'default',
  });
  // The site answers 200 with index.html for a file it does not have (web/hosting.json, the last rewrite).
  if (!response.ok || !(response.headers.get('Content-Type') ?? '').includes('json')) throw new Error('not a data file');
  return (await response.json()) as unknown;
}

const isRecord = (value: unknown): value is Record<string, unknown> => typeof value === 'object' && value !== null && !Array.isArray(value);

/** Whether a loaded file is the data of `code`: a wrong file must never reach the engine. */
export function isCodeData(value: unknown, code: string): value is CodeData {
  if (!isRecord(value) || typeof value['version'] !== 'number') return false;
  if (!isRecord(value['countries']) || !isRecord(value['examples']) || !isRecord(value['country_calling_codes'])) return false;
  const codes = [value['country_calling_codes'], value['nonGeographic']].filter(isRecord);
  // Object.keys, not `in`: an inherited name is no code. (Object.hasOwn is newer than the oldest browser of the build.)
  return codes.some((list) => Object.keys(list).includes(code));
}
