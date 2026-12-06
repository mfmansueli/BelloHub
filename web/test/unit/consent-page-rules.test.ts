// F3: the consent page's rules (forms plan G3, canvas 12.3 and 13, D17, D191): what stops "Sign", the guardian of a
// client under 18, the typed name as the accessible way to sign, the selfie only when the consent asks, and the
// strokes of a finger signature.

import { describe, expect, it } from 'vitest';

import { EMPTY_CONSENT, MIN_INK, consentProblems, hasConsentDraft, hasSignature, inkLength, signedConsent, stepsOf } from '../../src/routes/form/consent/consentRules';
import { cameraProblem, looksLikeComputer, selfieCrop } from '../../src/routes/form/consent/device';
import { MAX_POINTS, addPoint, compactStrokes, padPoint, strokesPath } from '../../src/routes/form/consent/signature';
import type { ConsentDraft, ConsentToSign, Stroke } from '../../src/routes/form/consent/types';

function makeConsent(change: Partial<ConsentToSign> = {}): ConsentToSign {
  return { title: 'Microneedling consent', text: 'Line one.\nLine two.', version: 2, textHash: '3f9a21c7', asksSelfie: false, ...change };
}

/** A line across half the pad: well over the least ink a signature needs. */
const LINE: Stroke[] = [{ points: [{ x: 0.1, y: 0.5 }, { x: 0.6, y: 0.5 }] }];

function makeDraft(change: Partial<ConsentDraft> = {}): ConsentDraft {
  return { ...EMPTY_CONSENT, signerName: 'Ana Souza', agreed: true, strokes: LINE, ...change };
}

describe('the consent page', () => {
  it('asks, in the order of the page, for the name, the agreement and the signature', () => {
    expect(consentProblems(EMPTY_CONSENT, makeConsent(), false)).toEqual(['signerName', 'agree', 'signature']);
    expect(consentProblems(makeDraft(), makeConsent(), false)).toEqual([]);
  });

  it('for someone under 18 also asks for their name and who the guardian is (D17)', () => {
    const draft = makeDraft({ forMinor: true });
    expect(consentProblems(draft, makeConsent(), false)).toEqual(['minorName', 'relation']);
    expect(consentProblems({ ...draft, minorName: 'Laura Souza', relation: 'mother' }, makeConsent(), false)).toEqual([]);
  });

  it('a tap is not a signature; a line is; the typed name is the accessible way to sign', () => {
    expect(hasSignature(makeDraft({ strokes: [{ points: [{ x: 0.5, y: 0.5 }] }] }))).toBe(false);
    expect(hasSignature(makeDraft())).toBe(true);
    expect(hasSignature(makeDraft({ strokes: [], typedSignature: true }))).toBe(true);
    // Typed or drawn, the name stays required.
    expect(consentProblems(makeDraft({ strokes: [], typedSignature: true, signerName: ' ' }), makeConsent(), false)).toEqual(['signerName']);
  });

  it('measures ink in the same units across and down', () => {
    expect(inkLength(LINE)).toBeCloseTo(0.5);
    expect(inkLength([{ points: [{ x: 0, y: 0 }, { x: 0, y: 0.9 }] }])).toBeCloseTo(0.3);
    expect(MIN_INK).toBeLessThan(0.5);
  });

  it('asks for the selfie only on its own step, and only when the consent asks (D191)', () => {
    const consent = makeConsent({ asksSelfie: true });
    expect(stepsOf(consent)).toBe(2);
    expect(stepsOf(makeConsent())).toBe(1);
    expect(consentProblems(makeDraft(), consent, false)).toEqual([]);
    expect(consentProblems(makeDraft(), consent, true)).toEqual(['selfie']);
    expect(consentProblems(makeDraft({ selfie: 'JPEG' }), consent, true)).toEqual([]);
  });

  it('hands over the signed consent with the text version and hash, nothing more', () => {
    const now = new Date('2026-12-10T14:02:00Z');
    const signed = signedConsent(makeDraft({ signerName: '  Ana Souza ' }), makeConsent(), { png: 'PNG', localeId: 'pt-BR', now });
    expect(signed).toEqual({
      version: 2,
      textHash: '3f9a21c7',
      signedName: 'Ana Souza',
      minor: null,
      agreedAt: '2026-12-10T14:02:00.000Z',
      signature: { method: 'drawn', png: 'PNG', strokes: LINE },
      selfieJpeg: null,
      localeId: 'pt-BR',
    });
  });

  it('a guardian signs for the minor; a selfie that the consent did not ask for never goes', () => {
    const draft = makeDraft({ forMinor: true, minorName: ' Laura ', relation: 'father', typedSignature: true, selfie: 'JPEG' });
    const signed = signedConsent(draft, makeConsent(), { png: 'NAME-PNG', localeId: 'en', now: new Date(0) });
    expect(signed?.minor).toEqual({ name: 'Laura', relation: 'father' });
    expect(signed?.signature).toEqual({ method: 'typed', png: 'NAME-PNG' });
    expect(signed?.selfieJpeg).toBeNull();
  });

  it('gives nothing while something is missing', () => {
    expect(signedConsent(makeDraft({ agreed: false }), makeConsent(), { png: 'PNG', localeId: 'en', now: new Date(0) })).toBeNull();
    expect(signedConsent(makeDraft(), makeConsent(), { png: null, localeId: 'en', now: new Date(0) })).toBeNull();
  });

  it('knows when leaving would lose something', () => {
    expect(hasConsentDraft(EMPTY_CONSENT)).toBe(false);
    expect(hasConsentDraft({ ...EMPTY_CONSENT, agreed: true })).toBe(true);
    expect(hasConsentDraft({ ...EMPTY_CONSENT, strokes: LINE })).toBe(true);
  });
});

describe('the finger signature', () => {
  it('places a point in the pad, clamped inside it', () => {
    const box = { left: 10, top: 20, width: 300, height: 100 };
    expect(padPoint(160, 70, box)).toEqual({ x: 0.5, y: 0.5 });
    expect(padPoint(-50, 500, box)).toEqual({ x: 0, y: 1 });
  });

  it('starts a stroke, adds points that moved, skips points that did not', () => {
    let strokes = addPoint([], { x: 0.1, y: 0.1 }, true);
    strokes = addPoint(strokes, { x: 0.1001, y: 0.1 }, false);
    strokes = addPoint(strokes, { x: 0.2, y: 0.1 }, false);
    strokes = addPoint(strokes, { x: 0.5, y: 0.5 }, true);
    expect(strokes).toEqual([{ points: [{ x: 0.1, y: 0.1 }, { x: 0.2, y: 0.1 }] }, { points: [{ x: 0.5, y: 0.5 }] }]);
  });

  it('stops taking points past the limit, so the sealed signature stays small', () => {
    const full: Stroke[] = [{ points: Array.from({ length: MAX_POINTS }, (_, index) => ({ x: index / MAX_POINTS, y: 0.5 })) }];
    expect(addPoint(full, { x: 0.9, y: 0.9 }, true)).toEqual(full);
  });

  it('draws the strokes as one path, a lone tap as a dot', () => {
    expect(strokesPath([{ points: [{ x: 0, y: 0 }, { x: 1, y: 1 }] }, { points: [{ x: 0.5, y: 0.5 }] }], 300, 100)).toBe('M0 0L300 100M150 50h0.1');
  });

  it('rounds what travels to three decimals', () => {
    expect(compactStrokes([{ points: [{ x: 0.123456, y: 0.98765 }] }])).toEqual([{ points: [{ x: 0.123, y: 0.988 }] }]);
  });
});

describe('the selfie camera', () => {
  it('reads why the camera did not start', () => {
    expect(cameraProblem({ name: 'NotAllowedError' })).toBe('denied');
    expect(cameraProblem({ name: 'NotFoundError' })).toBe('none');
    expect(cameraProblem({ name: 'OverconstrainedError' })).toBe('none');
    expect(cameraProblem(new Error('x'))).toBe('failed');
    expect(cameraProblem(null)).toBe('failed');
  });

  it('keeps the centre square of the frame', () => {
    expect(selfieCrop(1280, 720)).toEqual({ x: 280, y: 0, side: 720 });
    expect(selfieCrop(720, 1280)).toEqual({ x: 0, y: 280, side: 720 });
  });

  it('offers the phone first only on a computer: a fine pointer and no touch', () => {
    expect(looksLikeComputer({ finePointer: true, touchPoints: 0 })).toBe(true);
    expect(looksLikeComputer({ finePointer: true, touchPoints: 5 })).toBe(false);
    expect(looksLikeComputer({ finePointer: false, touchPoints: 0 })).toBe(false);
  });
});
