// The phone field in a real browser (D156): what a key, a paste, an undo or a keyboard that composes does to the text,
// the caret and the country; the searchable country list; the errors; and that nothing typed ever leaves the site.

import { chooseService, chooseSlot, DEFAULTS, fillYou } from './flows';
import { expect, open, test } from './support';
import type { Locator, Page } from '@playwright/test';

const HOUR = 60;

/** Bk-5 of a professional in Brazil, with the engine there (the hint with the example needs it). */
async function openYou(page: Page, slug: string): Promise<Locator> {
  await chooseService(page, slug);
  await chooseSlot(page);
  const phone = page.getByTestId('phone');
  await expect(phone).toBeVisible();
  await expect(page.locator('.field-hint').filter({ hasText: '1' }).first()).toBeVisible();
  return phone;
}

/** The text with the caret (or the selection) marked by "|". */
function caret(field: Locator): Promise<string> {
  return field.evaluate((element) => {
    const input = element as HTMLInputElement;
    const start = input.selectionStart ?? 0;
    const end = input.selectionEnd ?? 0;
    const text = input.value;
    return start === end ? `${text.slice(0, start)}|${text.slice(start)}` : `${text.slice(0, start)}|${text.slice(start, end)}|${text.slice(end)}`;
  });
}

async function select(field: Locator, start: number, end = start): Promise<void> {
  await field.evaluate((element, [from, to]) => {
    (element as HTMLInputElement).setSelectionRange(from ?? 0, to ?? 0);
  }, [start, end]);
}

/** Copies `text` through another field with the keyboard, so the paste is the browser's own. */
async function copy(page: Page, text: string): Promise<void> {
  const name = page.getByTestId('name');
  await name.fill(text);
  await name.focus();
  await page.keyboard.press('ControlOrMeta+a');
  await page.keyboard.press('ControlOrMeta+c');
}

async function chooseCountry(page: Page, id: string, search: string, country: string): Promise<void> {
  await page.getByTestId(`${id}-country`).click();
  await page.getByTestId(`${id}-countries-search`).fill(search);
  await page.getByTestId(`${id}-countries-${country}`).click();
  // The page behind is out of reach until the list is closed.
  await expect(page.getByTestId(`${id}-countries`)).toBeHidden();
}

test.describe('typing a phone', () => {
  test('formats as she types, with the caret where she is', async ({ page, slugFor }) => {
    const phone = await openYou(page, slugFor('maria'));
    await phone.focus();
    await page.keyboard.type('11912345678');
    expect(await caret(phone)).toBe('(11) 91234-5678|');
    await expect(page.getByTestId('phone-country')).toHaveText('+55');
  });

  test('a key in the middle, a delete over the mask, a replaced selection', async ({ page, slugFor }) => {
    const phone = await openYou(page, slugFor('maria'));
    await phone.focus();
    await page.keyboard.type('1191234567');
    await select(phone, '(11) 91'.length);
    await page.keyboard.type('9');
    expect((await caret(phone)).replace(/[^0-9|]/g, '')).toBe('11919|234567');
    await page.keyboard.press('Backspace');
    expect((await caret(phone)).replace(/[^0-9|]/g, '')).toBe('1191|234567');
    await page.keyboard.press('Delete');
    expect((await caret(phone)).replace(/[^0-9|]/g, '')).toBe('1191|34567');
    // Just after the hyphen the key goes over it and takes a digit.
    await phone.fill('11912345678');
    await select(phone, '(11) 91234-'.length);
    await page.keyboard.press('Backspace');
    expect((await caret(phone)).replace(/[^0-9|]/g, '')).toBe('119123|5678');
    await select(phone, 0, (await phone.inputValue()).length);
    await page.keyboard.type('2');
    await expect(phone).toHaveValue('2');
    await page.keyboard.press('Backspace');
    await expect(phone).toHaveValue('');
  });

  test('a pasted international number moves the country, and undo gives back exactly what was there', async ({ page, slugFor }) => {
    const phone = await openYou(page, slugFor('maria'));
    const country = page.getByTestId('phone-country');
    await copy(page, '+33 6 12 34 56 78');
    await phone.focus();
    await page.keyboard.type('11');
    await page.keyboard.press('ControlOrMeta+a');
    await page.keyboard.press('ControlOrMeta+v');
    await expect(country).toHaveAttribute('data-country', 'FR');
    await expect(country).toHaveText('+33');
    await expect(phone).toHaveValue('06 12 34 56 78');
    await page.keyboard.press('ControlOrMeta+z');
    await expect(country).toHaveAttribute('data-country', 'BR');
    await expect(phone).toHaveValue('(11)');
    await page.keyboard.press('ControlOrMeta+Shift+z');
    await expect(country).toHaveAttribute('data-country', 'FR');
    await expect(phone).toHaveValue('06 12 34 56 78');
    await page.keyboard.press('ControlOrMeta+z');
    await page.keyboard.press('ControlOrMeta+z');
    await expect(phone).toHaveValue('1');
  });

  test('a 00 number shows its own country, a deleted +1 gives the country back, and a country not taken is explained', async ({ page, slugFor }) => {
    const phone = await openYou(page, slugFor('maria'));
    const code = page.getByTestId('phone-country');
    // In Brazil 00 is followed by a carrier, so it is tried in Portugal.
    await chooseCountry(page, 'phone', 'portugal', 'PT');
    await phone.focus();
    await page.keyboard.type('0033612345678');
    await expect(code).toHaveText('+33');
    await expect(phone).toHaveValue('+33 6 12 34 56 78');
    await chooseCountry(page, 'phone', 'Brazil', 'BR');
    await expect(code).toHaveText('+33');
    await expect(page.locator('.field-hint').filter({ hasText: '+33' })).toBeVisible();
    await phone.focus();
    await page.keyboard.press('ControlOrMeta+a');
    await page.keyboard.press('Backspace');
    await page.keyboard.type('+1');
    await expect(code).toHaveText('+1');
    await page.keyboard.press('Backspace');
    await page.keyboard.press('Backspace');
    await expect(phone).toHaveValue('');
    await expect(code).toHaveText('+55');
  });

  test('a cut takes the digits out and keeps the rest formatted', async ({ page, slugFor }) => {
    const phone = await openYou(page, slugFor('maria'));
    await phone.fill('11912345678');
    await phone.focus();
    await select(phone, '(11) 91234-'.length, '(11) 91234-5678'.length);
    await page.keyboard.press('ControlOrMeta+x');
    expect((await phone.inputValue()).replace(/\D/g, '')).toBe('1191234');
  });

  test('a keyboard that composes is left alone until it is done', async ({ page, slugFor, browserName }) => {
    test.skip(browserName !== 'chromium', 'only Chromium can compose from a test');
    const phone = await openYou(page, slugFor('maria'));
    await phone.focus();
    const session = await page.context().newCDPSession(page);
    await session.send('Input.imeSetComposition', { text: '１１９１２', selectionStart: 5, selectionEnd: 5 });
    await expect(phone).toHaveValue('１１９１２');
    await session.send('Input.insertText', { text: '１１９１２３４５６７８' });
    await expect(phone).toHaveValue('(11) 91234-5678');
  });

  test('the confirmation is read by itself: a number with its own code is the same number', async ({ page, slugFor }) => {
    await openYou(page, slugFor('maria'));
    await page.getByTestId('name').fill(DEFAULTS.name);
    await page.getByTestId('phone').fill('11 91234 5678');
    await page.getByTestId('email').fill(DEFAULTS.email);
    await page.getByTestId('confirm-email').fill(DEFAULTS.email);
    await page.getByTestId('confirm-phone').fill('+55 (11) 91234-5678');
    expect(await page.getByTestId('confirm-phone').inputValue()).toMatch(/^\+55/);
    await page.getByTestId('send-code').click();
    await expect(page.getByTestId('code')).toBeVisible();
  });

  test('the same digits in another country are refused as different', async ({ page, slugFor }) => {
    await openYou(page, slugFor('maria'));
    await page.getByTestId('name').fill(DEFAULTS.name);
    await page.getByTestId('email').fill(DEFAULTS.email);
    await page.getByTestId('confirm-email').fill(DEFAULTS.email);
    await chooseCountry(page, 'phone', 'united states', 'US');
    await page.getByTestId('phone').fill('(415) 555-2671');
    await page.getByTestId('confirm-phone').fill('+44 4155552671');
    await page.getByTestId('send-code').click();
    await expect(page.getByTestId('confirm-phone')).toHaveAttribute('aria-invalid', 'true');
    await expect(page.getByRole('alert')).toHaveCount(1);
    await expect(page.getByTestId('confirm-phone')).toBeFocused();
  });
});

test.describe('the country list', () => {
  test('is searched by name and code, Enter never sends the form, and focus comes back', async ({ page, slugFor }) => {
    const phone = await openYou(page, slugFor('maria'));
    const button = page.getByTestId('phone-country');
    await phone.fill('612345678');
    await button.click();
    const search = page.getByTestId('phone-countries-search');
    await expect(page.getByTestId('phone-countries-list').locator('li').first()).toContainText('+55');
    await search.fill('zzzz');
    await expect(page.getByTestId('phone-countries-none')).not.toBeEmpty();
    await search.focus();
    await page.keyboard.press('Enter');
    await expect(page.getByTestId('phone-countries')).toBeVisible();
    await expect(page.getByTestId('name')).not.toHaveAttribute('aria-invalid', 'true');
    await search.fill('+33');
    await page.getByTestId('phone-countries-FR').click();
    await expect(page.getByTestId('phone-countries')).toBeHidden();
    await expect(button).toBeFocused();
    await expect(button).toHaveAttribute('data-country', 'FR');
    await expect(button).toHaveAccessibleName(/France/);
    await expect(phone).toHaveValue('6 12 34 56 78');
    await page.keyboard.press('Enter');
    await expect(page.getByTestId('phone-countries')).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(page.getByTestId('phone-countries')).toBeHidden();
    await expect(button).toBeFocused();
    await expect(page.getByTestId('name')).not.toHaveAttribute('aria-invalid', 'true');
  });

  test('inside another sheet, closing the list keeps the sheet and what she typed', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}/data`);
    await page.getByTestId('ask-copy').click();
    await page.getByTestId('request-name').fill(DEFAULTS.name);
    await chooseCountry(page, 'request-phone', 'france', 'FR');
    await expect(page.getByTestId('request-sheet')).toBeVisible();
    await expect(page.getByTestId('request-name')).toHaveValue(DEFAULTS.name);
    await expect(page.getByTestId('request-phone-country')).toBeFocused();
    await page.getByTestId('request-phone-country').click();
    await expect(page.getByTestId('request-phone-countries')).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(page.getByTestId('request-phone-countries')).toBeHidden();
    await expect(page.getByTestId('request-sheet')).toBeVisible();
  });
});

test.describe('when the checker cannot load', () => {
  test('the text stays, the form says so, and the same tap works once the network is back', async ({ page, slugFor }) => {
    await page.route('**/assets/engine-*', (route) => route.abort());
    await chooseService(page, slugFor('maria'));
    await chooseSlot(page);
    await fillYou(page);
    await expect(page.getByTestId('phone')).toHaveAttribute('aria-invalid', 'true');
    await expect(page.getByTestId('phone')).toHaveValue('11 91234 5678');
    await expect(page.getByRole('alert')).toHaveCount(1);
    await expect(page.getByRole('alert')).toContainText(/connection/i);
    await page.unroute('**/assets/engine-*');
    await page.getByTestId('send-code').click();
    await expect(page.getByTestId('code')).toBeVisible();
  });

  test('a missing data file (the site answers its own page) is a failed load, then works', async ({ page, slugFor }) => {
    await page.route('**/phone/**', (route) => route.fulfill({ status: 200, contentType: 'text/html', body: '<!doctype html>' }));
    await chooseService(page, slugFor('maria'));
    await chooseSlot(page);
    await fillYou(page);
    await expect(page.getByRole('alert')).toContainText(/connection/i);
    await page.unroute('**/phone/**');
    // Coming back to the field tries again.
    await page.getByTestId('name').focus();
    await page.getByTestId('phone').focus();
    await expect(page.getByTestId('phone')).toHaveValue('(11) 91234-5678');
    await page.getByTestId('send-code').click();
    await expect(page.getByTestId('code')).toBeVisible();
  });
});

test('nothing typed, pasted or searched leaves the site: only the engine and the data of a code are fetched', async ({ page, guard, slugFor }) => {
  const phone = await openYou(page, slugFor('maria'));
  const before = guard.requests.length;
  await copy(page, '+33 6 12 34 56 78');
  await phone.focus();
  await page.keyboard.type('11912345678');
  await page.keyboard.press('ControlOrMeta+a');
  await page.keyboard.press('ControlOrMeta+v');
  await expect(phone).toHaveValue('06 12 34 56 78');
  await page.getByTestId('confirm-phone').fill('+81 90 1234 5678');
  await chooseCountry(page, 'phone', 'canada', 'CA');
  await page.getByTestId('phone').fill('416 555 0123');
  const origin = new URL(page.url()).origin;
  const made = guard.requests.slice(before);
  for (const request of made) {
    expect(request.method).toBe('GET');
    expect(request.body).toBeNull();
    expect(request.url.replace(origin, '')).toMatch(/^\/(assets\/[\w.-]+|phone\/[\w.-]+\/\d{1,3}\.json)$/);
  }
  expect(made.some((request) => request.url.endsWith('/33.json'))).toBe(true);
});

test.describe('how it looks', () => {
  for (const [name, width, text] of [['320 px', 320, '100%'], ['320 px with text at 200 %', 320, '200%']] as const) {
    test(`${name}: nothing is cut, every control is at least 44 px`, async ({ page, slugFor }) => {
      await page.setViewportSize({ width, height: 640 });
      const phone = await openYou(page, slugFor('maria'));
      await page.evaluate((size) => { document.documentElement.style.fontSize = size; }, text);
      await phone.fill('11912345678');
      const button = page.getByTestId('phone-country');
      for (const control of [phone, button, page.getByTestId('confirm-phone')]) {
        const box = await control.boundingBox();
        expect(box?.height ?? 0).toBeGreaterThanOrEqual(44);
        expect((box?.x ?? 0) + (box?.width ?? 999)).toBeLessThanOrEqual(width);
      }
      // The whole number is inside its field.
      expect(await phone.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
      expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(width);
      await button.click();
      const list = page.getByTestId('phone-countries-list');
      await expect(list).toBeVisible();
      expect(await list.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
      const row = await page.getByTestId('phone-countries-BR').boundingBox();
      expect(row?.height ?? 0).toBeGreaterThanOrEqual(44);
    });
  }

  test.describe('in Arabic', () => {
    test.use({ locale: 'ar-SA' });

    test('the page is right to left and the number reads left to right, also in the list', async ({ page, slugFor }) => {
      const phone = await openYou(page, slugFor('maria'));
      await phone.focus();
      await page.keyboard.type('١١٩١٢٣٤٥٦٧٨');
      expect(await caret(phone)).toBe('(11) 91234-5678|');
      expect(await phone.evaluate((element) => getComputedStyle(element).direction)).toBe('ltr');
      const button = await page.getByTestId('phone-country').boundingBox();
      const field = await phone.boundingBox();
      expect(button?.x ?? 0).toBeGreaterThan(field?.x ?? 999);
      await page.getByTestId('phone-country').click();
      const code = page.getByTestId('phone-countries-BR').locator('.ltr');
      await expect(code).toHaveText('+55');
      expect(await code.evaluate((element) => getComputedStyle(element).direction)).toBe('ltr');
    });
  });
});

test.describe('what is sent', () => {
  test('a draft whose number was never checked opens the details with her text, never an empty step', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await openYou(page, slug);
    await fillYou(page);
    await expect(page.getByTestId('code')).toBeVisible();
    await page.evaluate((key) => {
      const stored = JSON.parse(sessionStorage.getItem(key) ?? '{}') as { v: number; draft: Record<string, unknown> };
      delete stored.draft['phoneE164'];
      stored.draft['phoneInput'] = '(11) 9123';
      sessionStorage.setItem(key, JSON.stringify(stored));
    }, `bh.draft.${slug}`);
    await page.reload();
    await expect(page.getByTestId('phone')).toHaveValue('(11) 9123');
    await expect(page.getByTestId('phone')).toHaveAttribute('aria-invalid', 'true');
    await page.getByTestId('phone').fill('11 91234 5678');
    await page.getByTestId('confirm-phone').fill('11 91234 5678');
    await page.getByTestId('send-code').click();
    await expect(page.getByTestId('code')).toBeVisible();
  });

  test('a number edited and not sent is never used by the browser Forward', async ({ page, slugFor }) => {
    await openYou(page, slugFor('maria'));
    await fillYou(page);
    await expect(page.getByTestId('code')).toBeVisible();
    await page.goBack();
    await page.getByTestId('phone').fill('11 96123 4567');
    await page.goForward();
    await expect(page.getByTestId('phone')).toHaveValue('(11) 96123-4567');
    await expect(page.getByTestId('confirm-phone')).toHaveValue('');
    await expect(page.getByTestId('code')).toHaveCount(0);
  });

  test('a second tap while the number is checked sends one code', async ({ page, guard, slugFor }) => {
    await openYou(page, slugFor('maria'));
    await page.getByTestId('name').fill(DEFAULTS.name);
    await page.getByTestId('phone').fill(DEFAULTS.phone);
    await page.getByTestId('confirm-phone').fill(DEFAULTS.phone);
    await page.getByTestId('email').fill(DEFAULTS.email);
    await page.getByTestId('confirm-email').fill(DEFAULTS.email);
    await page.getByTestId('send-code').evaluate((element) => {
      (element as HTMLButtonElement).click();
      (element as HTMLButtonElement).click();
    });
    await expect(page.getByTestId('code')).toBeVisible();
    expect(guard.requests.filter((request) => request.url.includes('sendEmailCode'))).toHaveLength(1);
  });

  test('one key costs little: the time of a key on this browser', async ({ page, slugFor }, testInfo) => {
    const phone = await openYou(page, slugFor('maria'));
    await phone.focus();
    // From the key reaching the page to its text and caret being in place.
    await page.evaluate(() => {
      const box = window as unknown as { keyTimes: number[]; keyStart: number };
      box.keyTimes = [];
      window.addEventListener('beforeinput', () => { box.keyStart = performance.now(); }, true);
      window.addEventListener('input', () => { box.keyTimes.push(performance.now() - box.keyStart); });
    });
    for (let round = 0; round < 8; round += 1) {
      await page.keyboard.type('11912345678');
      await page.keyboard.press('ControlOrMeta+a');
      await page.keyboard.press('Backspace');
    }
    const times = (await page.evaluate(() => (window as unknown as { keyTimes: number[] }).keyTimes)).sort((a, b) => a - b);
    expect(times).toHaveLength(96);
    const perKey = { median: times[48] ?? 99, p95: times[91] ?? 99 };
    testInfo.annotations.push({ type: 'time per key (ms)', description: JSON.stringify(perKey) });
    console.log('time per key (ms)', testInfo.project.name, perKey);
    expect(perKey.p95).toBeLessThan(16);
  });
});
