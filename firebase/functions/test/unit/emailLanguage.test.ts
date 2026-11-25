// The e-mails are client texts, so they follow the same language rules as the booking pages (docs/07 sections 4.1 to
// 4.7): scripts/check-client-texts.py applies the client rules of scripts/check-strings.py to every localization, the two
// derived ones included. And en-GB is en in British spelling, from the one word list the app and the web share.
import { execFileSync, spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

import { LOCALES } from '../../src/contracts/common.js';
import { EN_GB_SPELLING, britishSpelling } from '../../src/messaging/britishSpelling.js';
import { EMAIL_TEMPLATE_IDS, emailLabelsFor, emailTextsFor } from '../../src/messaging/emailTemplates.js';

const repo = (path: string): string => fileURLToPath(new URL(`../../../../${path}`, import.meta.url));
const hasPython = spawnSync('python3', ['--version']).status === 0;

describe('e-mail language', () => {
  it.skipIf(!hasPython)('every e-mail passes the client-text rules of check-strings.py', () => {
    const texts: Record<string, Record<string, string>> = {};
    for (const locale of LOCALES) {
      const entries: Record<string, string> = {};
      const all = emailTextsFor(locale);
      for (const id of EMAIL_TEMPLATE_IDS) {
        entries[`${id}.subject`] = all[id].subject;
        entries[`${id}.body`] = all[id].body;
      }
      for (const [name, value] of Object.entries(emailLabelsFor(locale))) entries[`label.${name}`] = value;
      texts[locale] = entries;
    }
    let output = '';
    try {
      execFileSync('python3', [repo('scripts/check-client-texts.py')], { input: JSON.stringify(texts), encoding: 'utf8' });
    } catch (error) {
      output = String((error as { stdout?: string }).stdout ?? error);
    }
    expect(output.trim()).toBe('');
  });

  it('en says canceled and en-GB cancelled', () => {
    expect(emailTextsFor('en').bookingCancelled.subject).toContain('was canceled');
    expect(emailTextsFor('en-GB').bookingCancelled.subject).toContain('was cancelled');
    expect(emailTextsFor('en-GB').bookingCancelled.body.startsWith('{professional} cancelled')).toBe(true);
  });

  it('keeps the case of the first letter', () => {
    expect(britishSpelling('Canceled. Labeling, traveled')).toBe('Cancelled. Labelling, travelled');
  });

  it('uses the same word list as the app and the booking pages', () => {
    const shared = JSON.parse(readFileSync(repo('Config/Locale/en-GB-spelling.json'), 'utf8')) as { words: Record<string, string> };
    expect(EN_GB_SPELLING).toEqual(shared.words);
  });
});
