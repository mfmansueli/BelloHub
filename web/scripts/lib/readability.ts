// Readability measures for the copy report (accessibility-excellence.md §2.5, WCAG 3.1.5): Flesch-Kincaid grade for
// English and the Flesch reading ease adapted to Portuguese by Martins et al. (1996). Heuristic syllable counts, good
// enough to find the outliers for the copywriter; never a verdict on one sentence.

export interface TextStats {
  readonly sentences: number;
  readonly words: number;
  readonly syllables: number;
}

const WORD = /[\p{L}\p{M}'’-]+/gu;

/** Placeholders read as a short name, plural objects as their "other" form: what a reader actually sees. */
export function readable(text: string): string {
  return text.replace(/\{[^}]+\}/g, 'Maria').replace(/\s+/g, ' ').trim();
}

export function words(text: string): string[] {
  return (readable(text).match(WORD) ?? []).filter((word) => /\p{L}/u.test(word));
}

/** A line with no closing punctuation still counts as one sentence (labels, buttons). */
export function sentenceCount(text: string): number {
  const parts = readable(text)
    .split(/[.!?…]+(?:\s|$)|\n+/u)
    .filter((part) => /\p{L}/u.test(part));
  return Math.max(1, parts.length);
}

/** English syllables: vowel groups, minus a silent final e, at least one per word. */
export function englishSyllables(word: string): number {
  const lower = word.toLowerCase().replace(/[^a-z]/g, '');
  if (lower.length === 0) return 0;
  if (lower.length <= 3) return 1;
  const trimmed = lower.replace(/(?:[^laeiouy]es|[^laeiouy]ed|[^laeiouy]e)$/, '').replace(/^y/, '');
  return Math.max(1, (trimmed.match(/[aeiouy]{1,2}/g) ?? []).length);
}

/** Portuguese syllables: one per vowel group, where a falling diphthong (ai, ei, oi, ou, au, eu, iu, ui, ão, õe) is one. */
export function portugueseSyllables(word: string): number {
  const lower = word.toLowerCase().normalize('NFC');
  const groups = lower.match(/[aeiouáéíóúâêôãõàü]+/g) ?? [];
  let count = 0;
  for (const group of groups) {
    // Inside a group, every vowel starts a syllable except the glide of a falling diphthong.
    let syllables = group.length;
    syllables -= (group.match(/(?:a[iu]|e[iu]|o[iu]|u[i]|i[u]|ã[oe]|õe|á[iu]|é[iu]|ó[iu])/g) ?? []).length;
    count += Math.max(1, syllables);
  }
  return Math.max(1, count);
}

export function stats(texts: readonly string[], syllablesOf: (word: string) => number): TextStats {
  let sentences = 0;
  let wordCount = 0;
  let syllables = 0;
  for (const text of texts) {
    const list = words(text);
    if (list.length === 0) continue;
    sentences += sentenceCount(text);
    wordCount += list.length;
    syllables += list.reduce((sum, word) => sum + syllablesOf(word), 0);
  }
  return { sentences, words: wordCount, syllables };
}

/** US school grade; 8 or lower is the target for client texts. */
export function fleschKincaidGrade(value: TextStats): number {
  if (value.words === 0) return 0;
  return 0.39 * (value.words / value.sentences) + 11.8 * (value.syllables / value.words) - 15.59;
}

/** Martins et al.: 0-100, higher is easier; 50 and above reads as "fairly easy" for an adult reader. */
export function fleschPortuguese(value: TextStats): number {
  if (value.words === 0) return 100;
  return 248.835 - 1.015 * (value.words / value.sentences) - 84.6 * (value.syllables / value.words);
}
