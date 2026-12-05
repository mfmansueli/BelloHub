import { GEOGRAPHIC_CALLING_CODES } from './callingCodes.generated.js';

/**
 * Whether a number in E.164 starts with the calling code of a country. No code is the start of another, so at most one
 * length matches. Nothing else about the number is read: the server holds no number plans (decision D of the phone plan).
 */
export function hasCountryCallingCode(e164: string): boolean {
  if (!e164.startsWith('+')) return false;
  return [1, 2, 3].some((length) => GEOGRAPHIC_CALLING_CODES.has(e164.slice(1, 1 + length)));
}
