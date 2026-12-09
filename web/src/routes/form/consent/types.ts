// F3, the consent page's own shapes (forms plan G, canvas 12.3 and 13, D191). The wire shapes (the published
// `PublicConsent`, the sealed `ConsentState` and its payload) are F1's (api/types.ts, payload.ts); the page fills
// F1's `ConsentState` from this draft when she signs (consentRules.ts).

export type { GuardianRelation } from '../payload';
import type { GuardianRelation } from '../payload';

export interface Stroke {
  /** Points in the pad's own units: x from 0 to 1 across, y from 0 to 1 down (the pad keeps its proportions). */
  readonly points: readonly { readonly x: number; readonly y: number }[];
}

/**
 * D223: a consent is one page to read and choose; the signature is its own screen, and the selfie its own step right
 * after it. Each is an entry of the browser's history (app/formHistory.ts), so Back goes to the page.
 */
export type ConsentStep = 'page' | 'sign' | 'selfie';

/** What she filled in on the page, in memory only. */
export interface ConsentDraft {
  /** Someone under 18 will be seen: she signs as their parent or guardian (D17). */
  readonly forMinor: boolean;
  /** Her full name: the client's, or the guardian's for a minor. */
  readonly signerName: string;
  readonly relation: GuardianRelation | null;
  readonly agreed: boolean;
  /** When she ticked "I have read and agree" (ISO), kept with the signature. */
  readonly agreedAt: string | null;
  readonly strokes: readonly Stroke[];
  /** WCAG 2.5.1: she chose to sign with her typed name instead of drawing (the name is required either way). */
  readonly typedSignature: boolean;
  /** The selfie as a JPEG (base64), when the consent asks for one. */
  readonly selfie: string | null;
  /** D227: the pages of her document she initialled (page 0 first), with when (ISO). */
  readonly initials: Readonly<Record<number, string>>;
  /** D227: the separate image-use tick, unticked at the start; she may sign without it. */
  readonly imageUse: boolean;
}
