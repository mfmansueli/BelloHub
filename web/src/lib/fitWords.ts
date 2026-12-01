// D119: a title of her own words (her business name, her name) keeps every word whole where it can. The longest word
// is measured in the title's own font; when it is wider than the column the title steps down just enough, never below
// MIN_SCALE, and only past that does the browser break the word (overflow-wrap: anywhere), the same "measure the
// words" rule as the app's LabelValueLayout and SegmentFitLayout (D110, D113).

export const MIN_SCALE = 0.72;

/** The font scale that lets a word `wordWidth` wide fit in `available`: 1 when it fits, else down to MIN_SCALE. */
export function fitScale(wordWidth: number, available: number): number {
  if (!(wordWidth > 0) || !(available > 0) || wordWidth <= available) return 1;
  return Math.max(MIN_SCALE, Math.floor((available / wordWidth) * 100) / 100);
}

/** The words of a title, split on any kind of space. */
export function wordsOf(text: string): string[] {
  return text.split(/\s+/u).filter((word) => word !== '');
}
