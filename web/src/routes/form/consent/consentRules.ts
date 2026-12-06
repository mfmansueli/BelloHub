// F3: the consent page's rules, pure (forms plan G3, canvas 12.3 and 13, D17, D191). What still stops "Sign", in the
// order the page shows it, and what the page hands over when she signs. Nothing here stores or sends anything.

import type { ConsentDraft, ConsentSigned, ConsentToSign, Stroke } from './types';

export const EMPTY_CONSENT: ConsentDraft = {
  forMinor: false,
  minorName: '',
  signerName: '',
  relation: null,
  agreed: false,
  strokes: [],
  typedSignature: false,
  selfie: null,
};

/** A name is at least two letters once trimmed (the intake page's rule, D17). */
const MIN_NAME = 2;
/** A drawn signature is a line, not a tap: at least this much ink, as a share of the pad's width. */
export const MIN_INK = 0.25;
export const MAX_NAME = 120;

export type ConsentProblem = 'minorName' | 'relation' | 'signerName' | 'agree' | 'signature' | 'selfie';

/** The length of every line drawn, in the pad's units (the width is 1). */
export function inkLength(strokes: readonly Stroke[], aspect = 3): number {
  let total = 0;
  for (const stroke of strokes) {
    for (let i = 1; i < stroke.points.length; i += 1) {
      const a = stroke.points[i - 1];
      const b = stroke.points[i];
      if (a === undefined || b === undefined) continue;
      // y runs over a pad `aspect` times wider than tall: measure in the same units across and down.
      total += Math.hypot(b.x - a.x, (b.y - a.y) / aspect);
    }
  }
  return total;
}

export function hasSignature(draft: ConsentDraft): boolean {
  return draft.typedSignature || inkLength(draft.strokes) >= MIN_INK;
}

/**
 * Everything that stops "Sign" (the selfie only when this step shows it), in the order of the page: who is seen, the
 * guardian's relation, her name, "I have read and agree", the signature, the selfie.
 */
export function consentProblems(draft: ConsentDraft, consent: ConsentToSign, withSelfie: boolean): ConsentProblem[] {
  const problems: ConsentProblem[] = [];
  if (draft.forMinor && draft.minorName.trim().length < MIN_NAME) problems.push('minorName');
  if (draft.forMinor && draft.relation === null) problems.push('relation');
  if (draft.signerName.trim().length < MIN_NAME) problems.push('signerName');
  if (!draft.agreed) problems.push('agree');
  if (!hasSignature(draft)) problems.push('signature');
  if (withSelfie && consent.asksSelfie && draft.selfie === null) problems.push('selfie');
  return problems;
}

/** The selfie is a second step after the signature (canvas 13, "Step 2 of 2"). */
export function stepsOf(consent: ConsentToSign): 1 | 2 {
  return consent.asksSelfie ? 2 : 1;
}

/**
 * The signed result, or null while something is missing. `png` is the picture of the signature as the page rendered it:
 * the drawing, or her typed name written out when she signed with it (F1's payload always carries a picture).
 */
export function signedConsent(draft: ConsentDraft, consent: ConsentToSign, input: { readonly png: string | null; readonly localeId: string; readonly now: Date }): ConsentSigned | null {
  if (consentProblems(draft, consent, true).length > 0) return null;
  if (input.png === null) return null;
  return {
    version: consent.version,
    textHash: consent.textHash,
    signedName: draft.signerName.trim(),
    minor: draft.forMinor && draft.relation !== null ? { name: draft.minorName.trim(), relation: draft.relation } : null,
    agreedAt: input.now.toISOString(),
    signature: draft.typedSignature ? { method: 'typed', png: input.png } : { method: 'drawn', png: input.png, strokes: draft.strokes },
    selfieJpeg: consent.asksSelfie ? draft.selfie : null,
    localeId: input.localeId,
  };
}

/** Something written, drawn or taken that leaving the page would lose. */
export function hasConsentDraft(draft: ConsentDraft): boolean {
  return draft.signerName.trim() !== '' || draft.minorName.trim() !== '' || draft.strokes.length > 0 || draft.selfie !== null || draft.agreed;
}
