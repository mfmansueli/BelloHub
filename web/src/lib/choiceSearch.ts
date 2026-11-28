// The search of a list of choices, the app's rule (D108 `ChoiceSearch`, D109): a search field from eight options on,
// matching the words anywhere, ignoring case and accents ("depilacao" finds "Depilação").

/** From this many options a list of choices gets a search field. Equal to `ChoiceSearch.threshold` in the app. */
export const SEARCH_THRESHOLD = 8;

/** Lower case, without accents and marks, in the page's language (Turkish dotted and dotless i stay apart). */
export function foldForSearch(text: string, locale: string): string {
  // Lower case first, so the Turkish capital İ becomes i before its dot is taken off as a mark.
  return text.toLocaleLowerCase(locale).normalize('NFD').replace(/\p{M}/gu, '').trim();
}

/** The options whose text contains the query; every option for an empty query. */
export function filterChoices<T>(options: readonly T[], query: string, text: (option: T) => string, locale: string): readonly T[] {
  const needle = foldForSearch(query, locale);
  if (needle === '') return options;
  return options.filter((option) => foldForSearch(text(option), locale).includes(needle));
}
