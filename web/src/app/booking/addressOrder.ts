// How an address is written on the page: the app's rule (BelloHub/Models/Business/BusinessLocationFormat.swift, used by
// the visit's address in VisitAddress.lines), mirrored here so a client's address reads the same in her booking and in
// the professional's app. The region list is the app's, checked against its source by the unit tests: change both.

/** Regions that write the city before the postal code ("Austin 78701", "London SW1A 1AA", "São Paulo 01310-100").
 * Everywhere else the code comes first ("1000-001 Lisboa", "28013 Madrid", "10115 Berlin"). */
export const CITY_FIRST_REGIONS: ReadonlySet<string> = new Set(['US', 'GB', 'IE', 'CA', 'AU', 'NZ', 'ZA', 'IN', 'ID', 'BR', 'AE', 'SA']);

/** Spaces trimmed and runs of white space (a pasted line break included) made one space. */
export function cleanText(text: string): string {
  return text.split(/\s+/u).filter(Boolean).join(' ');
}

/** The city and the postal code in the region's order; the city alone without a code. */
export function placeLine(city: string, postal: string, country: string | undefined): string {
  const town = cleanText(city);
  const code = cleanText(postal);
  if (code === '') return town;
  return CITY_FIRST_REGIONS.has((country ?? '').toUpperCase()) ? `${town} ${code}` : `${code} ${town}`;
}
