// The readability report of the client copy (accessibility-excellence.md §2.5, WCAG 3.1.5 Reading Level, AAA): the
// booking pages (src/i18n) and the e-mails (firebase/functions/src/messaging/emailTemplates.ts) in en, en-GB and
// pt-BR. English: Flesch-Kincaid grade, target 8 or lower. Portuguese: Flesch reading ease adapted by Martins et al.,
// target 50 or higher. It lists the longest-reading strings for the copywriter. The other languages are the
// translator's review. Report-only (exit 0); `--gate` fails when the e-mails miss their target, for when the copy
// pass has brought them in.
//
//   npx tsx scripts/check-readability.ts            the report
//   npx tsx scripts/check-readability.ts --gate     the report, exit 1 if the e-mails miss the target

import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { englishSyllables, fleschKincaidGrade, fleschPortuguese, portugueseSyllables, stats, words } from './lib/readability';

const here = dirname(fileURLToPath(import.meta.url));
const i18n = resolve(here, '../src/i18n');
const templates = resolve(here, '../../firebase/functions/src/messaging/emailTemplates.ts');

const GRADE_TARGET = 8;
const EASE_TARGET = 50;
const OUTLIERS = 8;

type Message = string | Record<string, string>;

function pageTexts(locale: string): Map<string, string> {
  const catalog = JSON.parse(readFileSync(resolve(i18n, `${locale}.json`), 'utf8')) as Record<string, Message>;
  return new Map(Object.entries(catalog).map(([key, message]) => [key, typeof message === 'string' ? message : (message['other'] ?? '')]));
}

/** The subject and body strings of one written locale, read from the source (the e-mails have no JSON catalog). */
function emailTexts(locale: 'en' | 'pt-BR'): Map<string, string> {
  const source = readFileSync(templates, 'utf8');
  const start = source.indexOf(locale === 'en' ? '\n  en: {' : "\n  'pt-BR': {");
  const end = source.indexOf(locale === 'en' ? '\n  it: {' : "\n  'pt-PT': {", start);
  if (start < 0 || end < 0) throw new Error(`no ${locale} block in emailTemplates.ts`);
  const block = source.slice(start, end);
  const found = new Map<string, string>();
  let template = '';
  for (const line of block.split('\n')) {
    const id = /^ {4}(\w+): \{$/.exec(line)?.[1];
    if (id !== undefined) template = id;
    const text = /^ {6}(subject|body): (['"])((?:\\.|(?!\2).)*)\2,?$/.exec(line);
    if (text !== null) found.set(`${template}.${text[1] ?? ''}`, (text[3] ?? '').replace(/\\n/g, '\n').replace(/\\(['"\\])/g, '$1'));
  }
  return found;
}

interface Row {
  readonly key: string;
  readonly score: number;
  readonly text: string;
}

const lines: string[] = [];
let gateFailed = false;

function report(label: string, texts: Map<string, string>, language: 'en' | 'pt', gate: boolean): void {
  const syllables = language === 'en' ? englishSyllables : portugueseSyllables;
  const measure = language === 'en' ? fleschKincaidGrade : fleschPortuguese;
  const all = stats([...texts.values()], syllables);
  const score = measure(all);
  const ok = language === 'en' ? score <= GRADE_TARGET : score >= EASE_TARGET;
  const unit = language === 'en' ? `grade ${score.toFixed(1)} (target <= ${GRADE_TARGET})` : `ease ${score.toFixed(0)} (target >= ${EASE_TARGET})`;
  lines.push(`${ok ? 'ok  ' : 'over'} ${label.padEnd(18)} ${unit}, ${all.words} words in ${texts.size} strings`);
  if (gate && !ok) gateFailed = true;
  // The strings that pull the score: only sentences long enough for the formula to mean something.
  const rows: Row[] = [...texts.entries()]
    .filter(([, text]) => words(text).length >= 12)
    .map(([key, text]) => ({ key, text, score: measure(stats([text], syllables)) }))
    .sort((a, b) => (language === 'en' ? b.score - a.score : a.score - b.score))
    .filter((row) => (language === 'en' ? row.score > GRADE_TARGET + 2 : row.score < EASE_TARGET - 10))
    .slice(0, OUTLIERS);
  for (const row of rows) lines.push(`       ${row.score.toFixed(1).padStart(5)}  ${row.key}: ${row.text.replace(/\s+/g, ' ').slice(0, 110)}`);
}

report('pages en', pageTexts('en'), 'en', false);
report('pages en-GB', pageTexts('en-GB'), 'en', false);
report('pages pt-BR', pageTexts('pt-BR'), 'pt', false);
report('e-mails en', emailTexts('en'), 'en', true);
report('e-mails pt-BR', emailTexts('pt-BR'), 'pt', true);

process.stdout.write(`readability (report; the copywriter rewrites the outliers, the translator reviews the other languages)\n${lines.join('\n')}\n`);
process.exit(process.argv.includes('--gate') && gateFailed ? 1 : 0);
