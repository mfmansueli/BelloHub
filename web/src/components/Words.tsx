// A translated sentence that holds the professional's own words (her city, her area): each of them is shown in a
// `<bdi>`, so a name in another script keeps its own direction inside the sentence in every language, and the rest of
// the sentence stays the catalog's text (docs/07 section 2.5).

import type { JSX } from 'preact';

import { useI18n } from '../i18n';

/** A private-use character that no catalog text contains marks where each value goes. */
const MARK = '\uE000';
// In right-to-left languages `t` already wraps each value in an isolate (U+2066 to U+2069); the `<bdi>` does that here.
const PIECES = new RegExp(`[\u2066-\u2069]?${MARK}(\\w+)${MARK}[\u2066-\u2069]?`, 'g');

export function Words({ id, params }: { readonly id: string; readonly params: Readonly<Record<string, string>> }): JSX.Element {
  const { t } = useI18n();
  const marked = t(id, Object.fromEntries(Object.keys(params).map((name) => [name, `${MARK}${name}${MARK}`])));
  // `split` with a captured group gives text, name, text, name, ...: every odd piece is a value.
  const pieces = marked.split(PIECES);
  return <>{pieces.map((piece, index) => (index % 2 === 1 ? <bdi key={index}>{params[piece] ?? ''}</bdi> : piece))}</>;
}
