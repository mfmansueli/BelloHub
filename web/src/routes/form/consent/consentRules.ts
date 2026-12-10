// F3: the consent page's rules (forms plan G3, canvas 12.3 and 13, D17, D191). What still stops "Sign" and what is
// sealed are F1's (payload.ts `consentProblems`, `ConsentState`); this file adds what only a page that draws has: the
// ink a finger signature needs, the steps, and the draft read as F1's state. Nothing here stores or sends anything.

import type { PublicConsent } from '../../../api/types';
import { consentProblems as signatureProblems, type ConsentState } from '../payload';
import type { ConsentDraft, Stroke } from './types';

export const EMPTY_CONSENT: ConsentDraft = {
  forMinor: false,
  signerName: '',
  relation: null,
  agreed: false,
  agreedAt: null,
  strokes: [],
  typedSignature: false,
  selfie: null,
  initials: {},
  imageUse: false,
};

/** A drawn signature is a line, not a tap: at least this much ink, as a share of the pad's width. */
export const MIN_INK = 0.25;
/** F1's `CONSENT_LIMITS.nameChars`. */
export const MAX_NAME = 120;

/** What stops "Sign", named for the page's fields. */
export type ConsentProblem = 'initials' | 'relation' | 'signerName' | 'agree' | 'signature' | 'selfie';

/** D227: "Initial" on a page: her initials there now, or taken back (a second tap). Pure. */
export function togglingInitial(draft: ConsentDraft, page: number, now: Date): ConsentDraft {
  const initials =
    draft.initials[page] === undefined
      ? { ...draft.initials, [page]: now.toISOString() }
      : Object.fromEntries(Object.entries(draft.initials).filter(([key]) => Number(key) !== page));
  return { ...draft, initials };
}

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

/** The draft as F1's state; `png` is the picture of the signature, made only when she signs. */
export function consentStateOf(draft: ConsentDraft, png: string | null): ConsentState {
  return {
    agreed: draft.agreed,
    ...(draft.agreedAt === null ? {} : { agreedAt: new Date(draft.agreedAt) }),
    signedName: draft.signerName,
    isForMinor: draft.forMinor,
    ...(draft.forMinor && draft.relation !== null ? { relation: draft.relation } : {}),
    ...(png === null ? {} : { signaturePng: png }),
    ...(draft.selfie === null ? {} : { selfieJpeg: draft.selfie }),
    initials: Object.entries(draft.initials).map(([page, at]) => ({ page: Number(page), at })),
    imageUse: draft.imageUse,
  };
}

const FROM_F1 = { initials: 'initials', agree: 'agree', name: 'signerName', relation: 'relation', signature: 'signature', selfie: 'selfie' } as const;
/** The page's order, so the first one is the first field she meets (the document's pages come first). */
const ORDER: readonly ConsentProblem[] = ['initials', 'signerName', 'relation', 'agree', 'signature', 'selfie'];
/** While she draws there is no picture yet: the ink rule stands for it (the picture is made at "Sign"). */
const INKED = 'ink';

/**
 * Everything that stops "Sign", in the order of the page (D223: one page, the selfie right after the signature). The
 * page names them in its one-line hint ("Still needed: the signature and the selfie.") while "Sign" stays dimmed.
 */
export function consentProblems(draft: ConsentDraft, consent: PublicConsent): ConsentProblem[] {
  const found = signatureProblems(consentStateOf(draft, hasSignature(draft) ? INKED : null), consent).map((problem) => FROM_F1[problem]);
  return ORDER.filter((problem) => found.includes(problem));
}

/** Where the signature's "Done" leads: the selfie when the consent asks for one and none is taken yet, else the page. */
export function afterSignature(draft: ConsentDraft, consent: PublicConsent): 'selfie' | 'page' {
  return consent.asksSelfie && draft.selfie === null ? 'selfie' : 'page';
}

/** What she signed, as F1's state, or null while something is missing or the picture could not be made. */
export function signedConsent(draft: ConsentDraft, consent: PublicConsent, png: string | null): ConsentState | null {
  if (png === null || consentProblems(draft, consent).length > 0) return null;
  const state = consentStateOf(consent.asksSelfie ? draft : { ...draft, selfie: null }, png);
  return signatureProblems(state, consent).length === 0 ? state : null;
}

/** Something written, drawn or taken that leaving the page would lose. */
export function hasConsentDraft(draft: ConsentDraft): boolean {
  return draft.signerName.trim() !== '' || draft.strokes.length > 0 || draft.selfie !== null || draft.agreed || draft.imageUse || Object.keys(draft.initials).length > 0;
}
