// F3, the consent page's own shapes (forms plan G, canvas 12.3 and 13, D191). The wire shapes (the published consent,
// the sealed signature) are F1's; the page maps these onto them where it is wired in.

/** A consent by link as the page shows it: her text exactly as she wrote it, and how it must be signed. */
export interface ConsentToSign {
  readonly title: string;
  /** Her text, as it is (no AI, no edits): shown with its line breaks. */
  readonly text: string;
  readonly version: number;
  /** The hash of the text that was published; it goes back with the signature, so the copy proves which text was signed. */
  readonly textHash: string;
  /** D191: a selfie taken now with the front camera (injectables always, tattoo and PMU on by default, others off). */
  readonly asksSelfie: boolean;
}

/** The guardian's relation to the client under 18 (D17): mother, father or another guardian (F1's `ConsentGuardianRelation`). */
export type GuardianRelation = 'mother' | 'father' | 'otherGuardian';

export interface Stroke {
  /** Points in the pad's own units: x from 0 to 1 across, y from 0 to 1 down (the pad keeps its proportions). */
  readonly points: readonly { readonly x: number; readonly y: number }[];
}

/** What she filled in on the page, in memory only. */
export interface ConsentDraft {
  readonly forMinor: boolean;
  /** The full name of the person under 18 who will be seen. */
  readonly minorName: string;
  /** Her full name: the client's, or the guardian's for a minor. */
  readonly signerName: string;
  readonly relation: GuardianRelation | null;
  readonly agreed: boolean;
  readonly strokes: readonly Stroke[];
  /** WCAG 2.5.1: she chose to sign with her typed name instead of drawing (the name is required either way). */
  readonly typedSignature: boolean;
  /** The selfie as a JPEG (base64), when the consent asks for one. */
  readonly selfie: string | null;
}

/** What the page hands over when she signs: everything the sealed signature needs, nothing it does not. */
export interface ConsentSigned {
  readonly version: number;
  readonly textHash: string;
  readonly signedName: string;
  readonly minor: { readonly name: string; readonly relation: GuardianRelation } | null;
  readonly agreedAt: string;
  /** The picture of the signature (a PNG, base64): the drawing, or her typed name written out (the accessible way). */
  readonly signature: { readonly method: 'drawn'; readonly png: string; readonly strokes: readonly Stroke[] } | { readonly method: 'typed'; readonly png: string };
  readonly selfieJpeg: string | null;
  readonly localeId: string;
}
