// Where a person often leaves the area code out of her own number, so the hint asks for it.

const ASKS_AREA_CODE: ReadonlySet<string> = new Set(['AR', 'BR', 'CA', 'MX', 'US']);

export function asksAreaCode(country: string): boolean {
  return ASKS_AREA_CODE.has(country);
}
