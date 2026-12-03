// Short builders, so a fixture reads as one line.
import type { EditingCase, ParseCase } from '../types';

type ParseExtras = Partial<Omit<ParseCase, 'id' | 'kind' | 'input' | 'region' | 'ok'>>;

export const accepts = (id: string, kind: ParseCase['kind'], input: string, region: string | null, e164: string, extras: ParseExtras = {}): ParseCase => ({ id, kind, input, region, ok: true, e164, ...extras });

export const refuses = (id: string, kind: ParseCase['kind'], input: string, region: string | null, reason?: string, extras: ParseExtras = {}): ParseCase => ({ id, kind, input, region, ok: false, ...(reason === undefined ? {} : { reason }), ...extras });

interface EditExtras {
  readonly replacement?: string;
  readonly country?: string | null;
  readonly chosen?: boolean;
  readonly suggested?: string;
  readonly countryAfter?: string | null;
  readonly chosenAfter?: boolean;
  readonly isInternational?: boolean;
}

/** Country BR, not chosen; what comes out is what came in, unless the row says something else. */
export function edits(id: string, action: EditingCase['action'], before: string, after: string, extras: EditExtras = {}): EditingCase {
  const country = extras.country === undefined ? 'BR' : extras.country;
  const chosen = extras.chosen ?? false;
  return {
    id,
    kind: 'editing',
    before,
    action,
    replacement: extras.replacement ?? '',
    country,
    chosen,
    ...(extras.suggested === undefined ? {} : { suggested: extras.suggested }),
    after,
    countryAfter: extras.countryAfter === undefined ? country : extras.countryAfter,
    chosenAfter: extras.chosenAfter ?? chosen,
    isInternational: extras.isInternational ?? false,
  };
}
