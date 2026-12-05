// The shape of the shared telephone fixtures. The same JSON file is read by the web tests, the Swift tests and the
// server tests, so it holds plain values only.

export type Purpose = 'client' | 'business';

/**
 * identity: must never become another number, in any metadata version.
 * plan: depends on the numbering plan, so an update may change it, with a reason in the commit.
 */
export interface ParseCase {
  readonly id: string;
  readonly kind: 'identity' | 'plan';
  readonly input: string;
  readonly region: string | null;
  readonly purpose?: Purpose;
  readonly ok: boolean;
  readonly e164?: string;
  /** Only when the refusal must be this one. Without it, any refusal is right. */
  readonly reason?: string;
  readonly country?: string | null;
  readonly numberKind?: string;
  readonly national?: string;
  readonly international?: string;
}

export interface EqualCase {
  readonly id: string;
  readonly kind: 'equal';
  readonly a: readonly [text: string, country: string | null];
  readonly b: readonly [text: string, country: string | null];
  readonly result: 'same' | 'different' | 'unreadableFirst' | 'unreadableSecond';
}

/** A stored value or a link: only the shape is checked. */
export interface StructureCase {
  readonly id: string;
  readonly kind: 'structure';
  readonly value: string;
  readonly ok: boolean;
}

/** Digits typed one by one into an empty field, with what the field shows when the text is the first half of a step. */
export interface AsYouTypeCase {
  readonly id: string;
  readonly kind: 'asYouType';
  readonly region: string | null;
  readonly steps: readonly (readonly [typed: string, shown: string])[];
}

/** One edit. A bar is the caret, two bars are a selection. For `replaceAll` the bar is in `replacement`, the new text. */
export interface EditingCase {
  readonly id: string;
  readonly kind: 'editing';
  readonly before: string;
  readonly action: 'insert' | 'backspace' | 'deleteForward' | 'paste' | 'autofill' | 'cut' | 'replaceAll';
  readonly replacement: string;
  readonly country: string | null;
  readonly chosen: boolean;
  /** The country the field starts in. No field: none. */
  readonly suggested?: string;
  readonly after: string;
  readonly countryAfter: string | null;
  readonly chosenAfter: boolean;
  readonly isInternational: boolean;
}

export type FixtureCase = ParseCase | EqualCase | StructureCase | AsYouTypeCase | EditingCase;
