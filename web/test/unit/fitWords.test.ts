// D119: the longest word of her title decides how far the title steps down (lib/fitWords.ts).

import { describe, expect, it } from 'vitest';

import { MIN_SCALE, fitScale, wordsOf } from '../../src/lib/fitWords';

describe('fitScale', () => {
  it('keeps the size when the longest word fits', () => {
    expect(fitScale(200, 310)).toBe(1);
    expect(fitScale(310, 310)).toBe(1);
  });

  it('steps down just enough for a word a little too wide', () => {
    expect(fitScale(340, 310)).toBe(0.91);
  });

  it('never goes below the floor; past it the word breaks in the column', () => {
    expect(fitScale(900, 310)).toBe(MIN_SCALE);
  });

  it('ignores a column or word that has no width yet', () => {
    expect(fitScale(0, 310)).toBe(1);
    expect(fitScale(400, 0)).toBe(1);
  });
});

describe('wordsOf', () => {
  it('splits on any space, including no-break and ideographic spaces', () => {
    const noBreak = String.fromCodePoint(0xa0);
    const ideographic = String.fromCodePoint(0x3000);
    expect(wordsOf(` Studio${noBreak}Maria${ideographic}Rheinland-Pfalz `)).toEqual(['Studio', 'Maria', 'Rheinland-Pfalz']);
  });
});
