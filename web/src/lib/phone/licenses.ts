// The license texts of the telephone engine's libraries (MIT and Apache 2.0), a file of our own site.

import { pageLeave } from '../pageLeave';

const LICENSES_PATH = '/phone/licenses.txt';

export async function loadLicenses(fetchImpl: typeof fetch = fetch): Promise<string> {
  const leaving = pageLeave();
  if (leaving !== null) await leaving;
  const response = await fetchImpl(LICENSES_PATH, { credentials: 'omit', referrerPolicy: 'no-referrer' });
  // The site answers 200 with index.html for a file it does not have (web/hosting.json, the last rewrite).
  if (!response.ok || !(response.headers.get('Content-Type') ?? '').startsWith('text/plain')) throw new Error('no licenses');
  return response.text();
}
