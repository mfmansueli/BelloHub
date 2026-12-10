// F3: the consent page's rules (forms plan G3, canvas 12.3 and 13, D17, D191): what stops "Sign", the guardian of a
// client under 18, the typed name as the accessible way to sign, the selfie only when the consent asks, and the
// strokes of a finger signature.

import { describe, expect, it } from 'vitest';

import type { PublicConsent } from '../../src/api/types';
import { parsePublicConsent } from '../../src/api/parse';
import { EMPTY_CONSENT, MIN_INK, afterSignature, consentProblems, hasConsentDraft, hasSignature, inkLength, signedConsent, togglingInitial } from '../../src/routes/form/consent/consentRules';
import { cameraProblem, looksLikeComputer, selfieCrop } from '../../src/routes/form/consent/device';
import { MAX_POINTS, addPoint, padPoint, strokesPath } from '../../src/routes/form/consent/signature';
import type { ConsentDraft, Stroke } from '../../src/routes/form/consent/types';
import { buildConsentSignaturePayload } from '../../src/routes/form/payload';

const HASH = 'a'.repeat(64);
function makeConsent(change: Partial<PublicConsent> = {}): PublicConsent {
  return { consentID: 'c1', title: 'Microneedling consent', text: 'Line one.\nLine two.', version: 2, textHash: HASH, asksSelfie: false, ...change };
}

/** A line across half the pad: well over the least ink a signature needs. */
const LINE: Stroke[] = [{ points: [{ x: 0.1, y: 0.5 }, { x: 0.6, y: 0.5 }] }];

function makeDraft(change: Partial<ConsentDraft> = {}): ConsentDraft {
  return { ...EMPTY_CONSENT, signerName: 'Ana Souza', agreed: true, agreedAt: '2026-12-10T14:01:00.000Z', strokes: LINE, ...change };
}

describe('the consent page', () => {
  it('asks, in the order of the page, for the name, the agreement and the signature', () => {
    expect(consentProblems(EMPTY_CONSENT, makeConsent())).toEqual(['signerName', 'agree', 'signature']);
    // A full name, as on paper: two words at least (F1's rule).
    expect(consentProblems(makeDraft({ signerName: 'Ana' }), makeConsent())).toEqual(['signerName']);
    expect(consentProblems(makeDraft(), makeConsent())).toEqual([]);
  });

  it('for someone under 18 also asks who the guardian is (D17)', () => {
    const draft = makeDraft({ forMinor: true });
    expect(consentProblems(draft, makeConsent())).toEqual(['relation']);
    expect(consentProblems({ ...draft, relation: 'mother' }, makeConsent())).toEqual([]);
  });

  it('a tap is not a signature; a line is; the typed name is the accessible way to sign', () => {
    expect(hasSignature(makeDraft({ strokes: [{ points: [{ x: 0.5, y: 0.5 }] }] }))).toBe(false);
    expect(hasSignature(makeDraft())).toBe(true);
    expect(hasSignature(makeDraft({ strokes: [], typedSignature: true }))).toBe(true);
    // Typed or drawn, the name stays required.
    expect(consentProblems(makeDraft({ strokes: [], typedSignature: true, signerName: ' ' }), makeConsent())).toEqual(['signerName']);
  });

  it('measures ink in the same units across and down', () => {
    expect(inkLength(LINE)).toBeCloseTo(0.5);
    expect(inkLength([{ points: [{ x: 0, y: 0 }, { x: 0, y: 0.9 }] }])).toBeCloseTo(0.3);
    expect(MIN_INK).toBeLessThan(0.5);
  });

  it('asks for the selfie only when the consent asks (D191), last, after the signature (D223)', () => {
    const consent = makeConsent({ asksSelfie: true });
    expect(consentProblems(makeDraft(), makeConsent())).toEqual([]);
    expect(consentProblems(makeDraft(), consent)).toEqual(['selfie']);
    expect(consentProblems(EMPTY_CONSENT, consent)).toEqual(['signerName', 'agree', 'signature', 'selfie']);
    expect(consentProblems(makeDraft({ selfie: 'JPEG' }), consent)).toEqual([]);
  });

  it('the signature\'s "Done" goes on to the selfie only when one is asked and none is taken yet (D223)', () => {
    expect(afterSignature(makeDraft(), makeConsent({ asksSelfie: true }))).toBe('selfie');
    expect(afterSignature(makeDraft({ selfie: 'JPEG' }), makeConsent({ asksSelfie: true }))).toBe('page');
    expect(afterSignature(makeDraft(), makeConsent())).toBe('page');
  });

  it('hands over F1\'s state, which seals with the text version and hash and nothing more', () => {
    const now = new Date('2026-12-10T14:02:00Z');
    const signed = signedConsent(makeDraft({ signerName: '  Ana Souza ' }), makeConsent(), 'PNG');
    expect(signed).not.toBeNull();
    if (signed === null) return;
    expect(buildConsentSignaturePayload(signed, makeConsent(), { linkId: 'L', localeId: 'pt-BR', now })).toEqual({
      schema: 1,
      linkId: 'L',
      consentID: 'c1',
      version: 2,
      textHash: HASH,
      localeId: 'pt-BR',
      signedName: 'Ana Souza',
      signaturePng: 'PNG',
      agreedAt: '2026-12-10T14:01:00.000Z',
      submittedAt: '2026-12-10T14:02:00.000Z',
    });
  });

  it('a guardian signs as such; a selfie that the consent did not ask for never goes', () => {
    const draft = makeDraft({ forMinor: true, relation: 'father', typedSignature: true, selfie: 'JPEG' });
    const signed = signedConsent(draft, makeConsent(), 'NAME-PNG');
    expect(signed?.isForMinor).toBe(true);
    expect(signed?.relation).toBe('father');
    expect(signed?.signaturePng).toBe('NAME-PNG');
    expect(signed?.selfieJpeg).toBeUndefined();
    const withSelfie = signedConsent(draft, makeConsent({ asksSelfie: true }), 'NAME-PNG');
    expect(withSelfie?.selfieJpeg).toBe('JPEG');
  });

  it('gives nothing while something is missing', () => {
    expect(signedConsent(makeDraft({ agreed: false }), makeConsent(), 'PNG')).toBeNull();
    expect(signedConsent(makeDraft(), makeConsent(), null)).toBeNull();
    expect(signedConsent(makeDraft(), makeConsent({ asksSelfie: true }), 'PNG')).toBeNull();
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

describe('a consent as her own document (D227)', () => {
  const pages = [
    { sha256: 'b'.repeat(64), width: 1240, height: 1754 },
    { sha256: 'c'.repeat(64), width: 1240, height: 1754 },
  ];
  const documentConsent = (change: Partial<PublicConsent> = {}): PublicConsent =>
    makeConsent({ text: '', asksInitials: true, imageUse: 'Photos of my treatment on her page.', document: { fileName: 'termo.pdf', pages }, ...change });
  const at = new Date('2026-12-10T14:00:00.000Z');

  it('asks for her initials on every page first, then the rest, and the image-use tick never stops "Sign"', () => {
    expect(consentProblems(makeDraft(), documentConsent())).toEqual(['initials']);
    const one = togglingInitial(makeDraft(), 0, at);
    expect(consentProblems(one, documentConsent())).toEqual(['initials']);
    const both = togglingInitial(one, 1, at);
    expect(consentProblems(both, documentConsent())).toEqual([]);
    // Without initials asked, the pages are only read.
    expect(consentProblems(makeDraft(), documentConsent({ asksInitials: false }))).toEqual([]);
  });

  it('a second tap takes the initials of a page back, and initials count as something written', () => {
    const once = togglingInitial(EMPTY_CONSENT, 1, at);
    expect(once.initials).toEqual({ 1: at.toISOString() });
    expect(hasConsentDraft(once)).toBe(true);
    expect(togglingInitial(once, 1, at).initials).toEqual({});
    expect(hasConsentDraft({ ...EMPTY_CONSENT, imageUse: true })).toBe(true);
  });

  it('seals the pages initialled in order and the image use as yes or no, only when the consent asks', () => {
    const draft = togglingInitial(togglingInitial(makeDraft({ imageUse: true }), 1, at), 0, at);
    const state = signedConsent(draft, documentConsent(), 'iVBORw0KGgo=');
    expect(state).not.toBeNull();
    if (state === null) return;
    const payload = buildConsentSignaturePayload(state, documentConsent(), { linkId: 'l1', localeId: 'en', now: at });
    expect(payload.initials).toEqual([{ page: 0, at: at.toISOString() }, { page: 1, at: at.toISOString() }]);
    expect(payload.imageUse).toBe(true);
    const unticked = signedConsent(togglingInitial(togglingInitial(makeDraft(), 0, at), 1, at), documentConsent(), 'iVBORw0KGgo=');
    if (unticked === null) throw new Error('not signed');
    expect(buildConsentSignaturePayload(unticked, documentConsent(), { linkId: 'l1', localeId: 'en', now: at }).imageUse).toBe(false);
    // A consent of words only carries neither.
    const plain = signedConsent(makeDraft(), makeConsent(), 'iVBORw0KGgo=');
    if (plain === null) throw new Error('not signed');
    const words = buildConsentSignaturePayload(plain, makeConsent(), { linkId: 'l1', localeId: 'en', now: at });
    expect('initials' in words || 'imageUse' in words).toBe(false);
  });

  it('reads the published document, drops initials without one, and refuses no words and no pages', () => {
    const wire = { consentID: 'c1', version: 3, title: 'Peel', text: '', textHash: HASH, asksSelfie: false, imageUse: 'Photos.', asksInitials: true, document: { fileName: 'termo.pdf', pages } };
    expect(parsePublicConsent(wire)).toEqual({ ...wire });
    expect(parsePublicConsent({ ...wire, text: 'Words', document: undefined })).not.toHaveProperty('asksInitials');
    expect(() => parsePublicConsent({ ...wire, document: undefined })).toThrow();
    expect(() => parsePublicConsent({ ...wire, document: { pages: [] } })).toThrow();
    expect(() => parsePublicConsent({ ...wire, imageUse: '' })).toThrow();
  });
});
