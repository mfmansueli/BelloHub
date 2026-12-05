// Sending a form with a phone: one error at a time, the confirmation by meaning and not by digits, and the words.

import { describe, expect, it } from 'vitest';

import { codeData, fixtures, index } from '../../phone-engine/test/load';
import { createEngine, type Reason } from '../../phone-engine/src/engine';
import ar from '../../src/i18n/ar.json';
import en from '../../src/i18n/en.json';
import { checkCurrentPhone, checkPhone } from '../../src/lib/phone/checkPhone';
import { phoneErrorText } from '../../src/lib/phone/errorText';
import { createPhoneLoader } from '../../src/lib/phone/loader';
import { makeTranslate } from '../../src/i18n';

const loader = createPhoneLoader({
  importEngine: () => Promise.resolve({ createEngine }),
  fetchData: (code) => Promise.resolve(codeData(code)),
  index,
  timeoutMs: 1_000,
});
const entry = (text: string, country: string | null = 'BR'): { text: string; country: string | null; chosen: boolean } => ({ text, country, chosen: true });

describe('checkPhone', () => {
  it('accepts the number and says what is stored', async () => {
    expect(await checkPhone(entry('(11) 91234-5678'), null, loader)).toEqual({ ok: true, e164: '+5511912345678', country: 'BR' });
  });

  it('never shows two phone errors: a bad number comes before a confirmation that differs', async () => {
    expect(await checkPhone(entry('(11) 9123'), '(11) 2345-6789', loader)).toMatchObject({ ok: false, field: 'phone', reason: 'incomplete' });
    expect(await checkPhone(entry('(11) 91234-5678'), '(11) 2345-6789', loader)).toEqual({ ok: false, field: 'confirm', reason: 'different' });
    expect(await checkPhone(entry('(11) 91234-5678'), '', loader)).toEqual({ ok: false, field: 'confirm', reason: 'different' });
    expect(await checkPhone(entry('(11) 91234-5678'), 'abc', loader)).toEqual({ ok: false, field: 'confirm', reason: 'different' });
  });

  it('follows the shared fixtures of two texts in one form', async () => {
    for (const row of fixtures.cases) {
      if (row.kind !== 'equal' || row.a[1] !== row.b[1] || row.purpose !== 'client') continue;
      const check = await checkPhone(entry(row.a[0], row.a[1]), row.b[0], loader);
      const expected = row.result === 'same' ? { ok: true } : row.result === 'unreadableFirst' ? { field: 'phone' } : { field: 'confirm', reason: 'different' };
      expect(check, row.id).toMatchObject(expected);
    }
  });

  it('never sends a number of another country than the one shown (the engine came after the typing)', async () => {
    expect(await checkPhone(entry('0033612345678', 'PT'), null, loader)).toEqual({ ok: false, field: 'phone', reason: 'ambiguousPrefix' });
    expect(await checkPhone(entry('+33612345678', 'PT'), null, loader)).toMatchObject({ ok: true, e164: '+33612345678' });
    expect(await checkPhone(entry('00351912345678', 'PT'), null, loader)).toMatchObject({ ok: true, e164: '+351912345678' });
    expect(await checkPhone(entry('tel:+33-6-12-34-56-78', 'PT'), null, loader)).toMatchObject({ ok: true, e164: '+33612345678' });
  });

  it('says it could not check when the engine does not load', async () => {
    const broken = createPhoneLoader({ importEngine: () => Promise.reject(new Error('x')), fetchData: () => Promise.reject(new Error('x')), index, timeoutMs: 20 });
    expect(await checkPhone(entry('(11) 91234-5678'), '(11) 91234-5678', broken)).toMatchObject({ ok: false, field: 'phone', reason: 'engineUnavailable' });
  });
});

describe('checkCurrentPhone', () => {
  const screen = (text: string, confirm: string | null = null): { entry: ReturnType<typeof entry>; confirm: string | null } => ({ entry: entry(text), confirm });

  /** The screen changes once, while the number is being checked. */
  function changes(from: ReturnType<typeof screen>, to: ReturnType<typeof screen>): () => ReturnType<typeof screen> {
    let reads = 0;
    return () => {
      reads += 1;
      return reads === 1 ? from : to;
    };
  }

  it('keeps the answer when the text was only formatted meanwhile', async () => {
    const check = await checkCurrentPhone(changes(screen('11912345678', '11912345678'), screen('(11) 91234-5678', '(11) 91234-5678')), loader);
    expect(check).toMatchObject({ ok: true, e164: '+5511912345678' });
    expect(await checkCurrentPhone(changes(screen('119123'), screen('(11) 9123')), loader)).toMatchObject({ ok: false, reason: 'incomplete' });
  });

  it('checks the new text when it changed meanwhile: never the old number, and always an answer', async () => {
    expect(await checkCurrentPhone(changes(screen('11912345678'), screen('11961234567')), loader)).toMatchObject({ ok: true, e164: '+5511961234567' });
    expect(await checkCurrentPhone(changes(screen('11912345678'), screen('1196')), loader)).toMatchObject({ ok: false, reason: 'incomplete' });
    expect(await checkCurrentPhone(changes(screen('1196'), screen('11961234567')), loader)).toMatchObject({ ok: true, e164: '+5511961234567' });
    const moved = changes(screen('11912345678', '11912345678'), screen('11961234567', '11912345678'));
    expect(await checkCurrentPhone(moved, loader)).toMatchObject({ ok: false, field: 'confirm', reason: 'different' });
  });

  it('goes on while the text changes, and answers for the last one', async () => {
    const texts = ['1', '11', '119', '11912345678'];
    let reads = 0;
    const check = await checkCurrentPhone(() => {
      const text = texts[Math.min(Math.floor((reads + 1) / 2), texts.length - 1)] ?? '';
      reads += 1;
      return screen(text);
    }, loader);
    expect(check).toMatchObject({ ok: true, e164: '+5511912345678' });
  });
});

describe('phoneErrorText', () => {
  const t = makeTranslate(en, 'en');
  const words = (reason: Reason | 'different', country: string | null = 'BR', callingCode?: string): string =>
    phoneErrorText(t, 'en', { ok: false, field: 'phone', reason, ...(callingCode === undefined ? {} : { callingCode }) }, country);

  it('has words for every reason, and the groups of the plan share theirs', () => {
    const reasons: readonly Reason[] = [
      'empty', 'incomplete', 'tooShort', 'tooLong', 'inputTooLong', 'unsupportedText', 'extension', 'multiplePlus', 'multipleNumbers',
      'unknownCallingCode', 'nonGeographic', 'noCountry', 'ambiguousPrefix', 'invalidForCountry', 'notAContactType', 'needsData', 'engineUnavailable',
    ];
    for (const reason of reasons) expect(words(reason), reason).not.toMatch(/^(phone|bk5)\.|undefined|\{/);
    expect(words('tooShort')).toBe(words('incomplete'));
    expect(words('inputTooLong')).toBe(words('tooLong'));
    expect(words('nonGeographic')).toBe(words('unknownCallingCode'));
    for (const reason of ['unsupportedText', 'multiplePlus', 'multipleNumbers'] as const) expect(words(reason)).toBe(words('extension'));
    expect(words('different')).toBe(en['bk5.err.phoneMismatch']);
  });

  it('names the country only when the number was read with it', () => {
    expect(words('invalidForCountry')).toContain('Brazil');
    expect(words('invalidForCountry', 'BR', '55')).toContain('Brazil');
    expect(words('invalidForCountry', 'BR', '33')).not.toContain('Brazil');
    expect(words('invalidForCountry', null)).toBe(en['phone.err.notUsedAny']);
    expect(phoneErrorText(makeTranslate(ar, 'ar'), 'ar', { ok: false, field: 'phone', reason: 'invalidForCountry' }, 'BR')).toContain('البرازيل');
  });
});
