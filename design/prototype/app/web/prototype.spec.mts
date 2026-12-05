// One picture per WB code of design/prototype/app/catalog.json: pt-BR, light, default text, fictional data of the mock.
// Skips unless PROTOTYPE_DIR says where the pictures go. Each test stands alone, so one broken page loses only its own
// pictures.

import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

import type { Page } from '../../../../web/node_modules/@playwright/test/index.mjs';
import { CUSTOM_FORM } from '../../../../web/test/mock-server/fixtures';
import { bookUntilResult, chooseService, chooseSlot, DEFAULTS, EMAIL_CODE, fillYou, verify } from '../../../../web/test/e2e/flows';
import { expect, open, tap, test } from '../../../../web/test/e2e/support';

const OUT = process.env['PROTOTYPE_DIR'] ?? '';
const DAY = 24 * 60;
const WINDOW = { width: 402, height: 874 };
/** Every page is one whole picture, the legal texts too. */
const TALLEST = 14_000;

const operator = JSON.parse(readFileSync(resolve(import.meta.dirname, '../../../../Config/Legal/operator.json'), 'utf8')) as Record<'name' | 'address', string>;
/** The person's name inside the operator's, and the street: they never go in a picture. */
const PERSONAL = [/\(([^)]+)\)/.exec(operator.name)?.[1] ?? operator.name, operator.address.split(',')[0] ?? operator.address];

/** The mock professional writes in English; the prototype is read in Portuguese. */
const WORDS: Readonly<Record<string, string>> = {
  'Calm, careful facials for sensitive and reactive skin.\nBy appointment.': 'Limpeza de pele com calma, para peles sensíveis.\nCom hora marcada.',
  'Aesthetics technical course': 'Curso técnico em estética',
  'Dermaplaning certification': 'Certificado de dermaplaning',
  'Biosafety training': 'Curso de biossegurança',
  'Glow Facial': 'Limpeza de pele',
  'Brazilian Glow': 'Glow brasileiro',
  'Deep Cleansing': 'Limpeza profunda',
  'Protocol 360': 'Protocolo 360',
  'Eyebrow tint': 'Coloração de sobrancelha',
  'LED light': 'Luz de LED',
  'Hand and arm massage': 'Massagem nas mãos e braços',
  'Skin follow-up': 'Como está sua pele',
  'Your answers help prepare your next visit.': 'Suas respostas ajudam a preparar a próxima visita.',
  'How has your skin felt during the day?': 'Como sua pele fica durante o dia?',
  'Tight and flaky': 'Repuxando e descamando',
  'Oily by midday': 'Oleosa no meio do dia',
  Comfortable: 'Confortável',
  'Where does your skin feel driest?': 'Onde sua pele fica mais seca?',
  Forehead: 'Testa',
  Cheeks: 'Bochechas',
  'Around the mouth': 'Em volta da boca',
  'Did a product sting or redden your skin in the last weeks?': 'Algum produto ardeu ou deixou a pele vermelha nas últimas semanas?',
  'How many hours a day are you in the sun?': 'Quantas horas por dia você fica no sol?',
  'Did you start a new product? Which one?': 'Começou a usar um produto novo? Qual?',
  'Optional. Skin that reacts easily, products you avoid, a recent procedure.': 'Opcional. Pele que reage fácil, produtos que você evita, um procedimento recente.',
};

test.skip(OUT === '', 'PROTOTYPE_DIR says where the pictures go');
test.beforeAll(() => {
  if (OUT !== '') mkdirSync(OUT, { recursive: true });
});

function inPortuguese(value: unknown): unknown {
  if (typeof value === 'string') return WORDS[value] ?? value;
  if (Array.isArray(value)) return value.map(inPortuguese);
  if (value !== null && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, inPortuguese(item)]));
  return value;
}

test.beforeEach(async ({ page }) => {
  await page.route(/./, async (route) => {
    if (!['fetch', 'xhr'].includes(route.request().resourceType())) return route.fallback();
    const response = await route.fetch();
    if (!(response.headers()['content-type'] ?? '').includes('json')) return route.fulfill({ response });
    return route.fulfill({ response, json: inPortuguese(await response.json()) });
  });
});

/** Saves `<code>.png` once `ready` is on the page. A sheet covers the window, so it is taken as the window is. */
async function shot(page: Page, code: string, ready: string, sheet = false): Promise<void> {
  await expect(page.getByTestId(ready).first()).toBeVisible();
  await save(page, code, sheet);
}

/** Text only: no name or address of a real person, and the site's own address instead of the mock's. */
async function dress(page: Page): Promise<void> {
  const swaps = [[operator.address, 'Rua de Exemplo, 100'], [operator.name, 'Appolium Labs'], [new URL(page.url()).origin, 'https://bellohub.app']];
  await page.evaluate((pairs) => {
    const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    for (let node = walker.nextNode(); node !== null; node = walker.nextNode()) {
      for (const [from, to] of pairs) node.nodeValue = (node.nodeValue ?? '').split(from ?? '').join(to ?? '');
    }
    const focused = document.activeElement;
    if (focused instanceof HTMLElement && !focused.matches('input, textarea, select')) focused.blur();
  }, swaps);
  const text = await page.locator('body').innerText();
  for (const personal of PERSONAL) expect(text).not.toContain(personal);
}

/** The whole page as one tall window, so the bar at the bottom stays at the bottom. */
async function save(page: Page, code: string, sheet = false): Promise<void> {
  await page.evaluate(() => document.fonts.ready);
  await dress(page);
  if (!sheet) {
    const height = await page.evaluate(() => document.documentElement.scrollHeight);
    await page.setViewportSize({ width: WINDOW.width, height: Math.min(TALLEST, Math.max(WINDOW.height, height)) });
    await page.evaluate(() => window.scrollTo(0, 0));
  }
  await page.screenshot({ path: resolve(OUT, `${code}.png`), animations: 'disabled', caret: 'hide' });
  writeFileSync(resolve(OUT, `${code}.json`), JSON.stringify(await hotspots(page)));
  if (sheet) await saveToEnd(page, code);
  else await page.setViewportSize(WINDOW);
}

/** A sheet that scrolls: one more picture and its taps at each step down to its end (stitch.py joins them), then back. */
async function saveToEnd(page: Page, code: string): Promise<void> {
  const folder = resolve(OUT, 'long', code);
  const downs = [0];
  for (;;) {
    const from = downs[downs.length - 1] ?? 0;
    const sheet = await scrollSheet(page, from + 440);
    if (sheet === null) return;
    if (sheet.down <= from) {
      if (downs.length > 1) writeFileSync(resolve(folder, 'scroll.json'), JSON.stringify({ ...sheet, downs }));
      await scrollSheet(page, 0);
      return;
    }
    mkdirSync(folder, { recursive: true });
    await page.screenshot({ path: resolve(folder, `${downs.length}.png`), animations: 'disabled', caret: 'hide' });
    writeFileSync(resolve(folder, `${downs.length}.json`), JSON.stringify(await hotspots(page)));
    downs.push(sheet.down);
  }
}

/** Scrolls what scrolls in the open sheet and says where it got to; null when nothing scrolls. */
async function scrollSheet(page: Page, down: number): Promise<{ down: number; box: number[]; radius: number } | null> {
  return page.evaluate((to) => {
    const tall = [...document.querySelectorAll<HTMLElement>('[role="dialog"], [role="dialog"] *, dialog, dialog *')]
      .filter((el) => el.scrollHeight > el.clientHeight + 4 && ['auto', 'scroll'].includes(getComputedStyle(el).overflowY))
      .sort((a, b) => b.clientHeight - a.clientHeight)[0];
    if (tall === undefined) return null;
    tall.style.scrollBehavior = 'auto';
    tall.scrollTop = to;
    const box = tall.getBoundingClientRect();
    return { down: Math.round(tall.scrollTop), box: [box.x, box.y, box.width, box.height].map(Math.round),
             radius: Math.round(parseFloat(getComputedStyle(tall).borderTopLeftRadius) || 0) };
  }, down);
}

/** What can be tapped or typed in and is not covered, in the picture's own points (build.py --import takes it in). */
async function hotspots(page: Page): Promise<unknown> {
  return page.evaluate(() => {
    const kinds: Record<string, string> = { A: 'link', INPUT: 'field', TEXTAREA: 'field', SELECT: 'field' };
    const els = [...document.querySelectorAll<HTMLElement>('a[href], button, input, textarea, select, label, summary, [role="button"], [role="radio"], [role="checkbox"], [role="switch"]')]
      .filter((el) => !(el instanceof HTMLInputElement && ['radio', 'checkbox'].includes(el.type) && el.closest('label') !== null))
      .flatMap((el) => {
        const box = el.getBoundingClientRect();
        const top = document.elementFromPoint(box.x + box.width / 2, box.y + box.height / 2);
        if (el instanceof HTMLLabelElement && el.querySelector('input') === null && el.control !== null) return [];
        const off = el.matches(':disabled, [aria-disabled="true"]') ? { off: 1 } : {};
        if (box.width < 8 || box.height < 8 || top === null || !(el.contains(top) || top.contains(el))) return [];
        const inner = el.querySelector<HTMLElement>('[data-testid]');
        const id = el.dataset['testid'] ?? inner?.dataset['testid'] ?? el.getAttribute('href') ?? el.id;
        const label = (el.getAttribute('aria-label') ?? el.innerText).trim().replace(/\s+/g, ' ').slice(0, 80);
        const [x, y, w, h] = [box.x, box.y, box.width, box.height].map(Math.round);
        return [{ id, label, kind: kinds[el.tagName] ?? 'button', x, y, w, h, ...off }];
      });
    const sheet = document.querySelector('dialog[open], [role="dialog"]')?.getBoundingClientRect();
    const beside = sheet === undefined || sheet.y < 40 ? [] : [{ id: 'outside', label: '', kind: 'dismiss', x: 0, y: 0, w: window.innerWidth, h: Math.round(sheet.y) }];
    return { size: [window.innerWidth, window.innerHeight], els: [...beside, ...els] };
  });
}

async function shotSlots(page: Page, code: string): Promise<void> {
  await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
  await save(page, code);
}

// MARK: Booking

test('WB-01 to WB-03 booking page', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}`);
  await shot(page, 'WB-01', 'services');
  await page.getByTestId('credentials-open').click();
  await shot(page, 'WB-02', 'credentials-sheet', true);
  await page.keyboard.press('Escape');
  await expect(page.getByTestId('credentials-sheet')).toBeHidden();
  await page.getByTestId('lang-open').click();
  await shot(page, 'WB-03', 'lang-sheet', true);
});

test('WB-04 paused', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria-paused')}`);
  await shot(page, 'WB-04', 'paused');
});

test('WB-05 approval', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria-approval')}`);
  await shot(page, 'WB-05', 'approval');
});

test('WB-06 paused for this client', async ({ page, mock, slugFor }) => {
  const slug = slugFor('maria-noshow');
  // A number the fixture pauses online ('pauseOnline'), as the paused-gate e2e uses.
  const device = await mock.seedDevice(slug, DEFAULTS.email, '+551131234567');
  await page.context().addInitScript(
    ([key, value]) => {
      window.localStorage.setItem(key ?? '', value ?? '');
    },
    [`bh.device.${slug}`, JSON.stringify({ v: 1, email: DEFAULTS.email, token: device.token, expiresAt: device.expiresAt })],
  );
  await open(page, `/${slug}`);
  await shot(page, 'WB-06', 'paused-for-you');
});

test('WB-07 service and extras', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}`);
  await page.getByTestId('service-brazilian').click();
  await tap(page, 'addon-brow');
  await page.getByTestId('guests-1').click();
  await shot(page, 'WB-07', 'continue');
});

test('WB-08 where', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria-both')}/service`);
  await shot(page, 'WB-08', 'where-note');
});

test('WB-09 and WB-10 time and waiting list', async ({ page, slugFor }) => {
  await chooseService(page, slugFor('maria'));
  await page.locator('[data-testid^="slot-"]').first().click();
  await shotSlots(page, 'WB-09');
  await page.getByTestId('waitlist-open').click();
  await shot(page, 'WB-10', 'waitlist-sheet', true);
});

test('WB-11 offered time', async ({ page, mock, slugFor }) => {
  const slug = slugFor('maria');
  const offer = await mock.seedOffer(slug);
  await open(page, `/${slug}/time?offer=${offer.holdKey}`);
  await shot(page, 'WB-11', 'name');
});

test('WB-12 to WB-16 from her details to booked', async ({ page, slugFor }) => {
  test.slow();
  await chooseService(page, slugFor('maria'));
  await chooseSlot(page);
  await expect(page.getByTestId('name')).toBeVisible();
  await page.getByTestId('name').fill(DEFAULTS.name);
  await page.getByTestId('phone').fill(DEFAULTS.phone);
  await page.getByTestId('email').fill(DEFAULTS.email);
  for (const [id, text] of [['confirm-phone', DEFAULTS.phone], ['confirm-email', DEFAULTS.email]] as const) {
    if (await page.getByTestId(id).isVisible()) await page.getByTestId(id).fill(text);
  }
  await shot(page, 'WB-12', 'send-code');
  await fillYou(page);
  await shot(page, 'WB-13', 'code');
  await verify(page, { code: '000000' });
  await expect(page.getByRole('alert').first()).toBeVisible();
  await shot(page, 'WB-14', 'code');
  await page.getByTestId('code').fill(EMAIL_CODE);
  await page.getByTestId('verify').click();
  await shot(page, 'WB-15', 'confirm');
  await page.getByTestId('confirm').click();
  await shot(page, 'WB-16', 'booking-card');
});

test('WB-17 request sent', async ({ page, slugFor }) => {
  test.slow();
  await bookUntilResult(page, slugFor('maria-approval'));
  await shot(page, 'WB-17', 'request-sent');
});

test('WB-18 find my visit', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}/find`);
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await save(page, 'WB-18');
});

// MARK: Her visit

test('WB-19 to WB-24 her visit, moved and cancelled', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 3 * DAY });
  await open(page, `/m/${token}`);
  await shot(page, 'WB-19', 'actions');
  await open(page, `/m/${token}/reschedule`);
  await shotSlots(page, 'WB-22');
  await open(page, `/m/${token}/data`);
  await shot(page, 'WB-31', 'ask-copy');
  await open(page, `/m/${token}/cancel`);
  await shot(page, 'WB-23', 'confirm-cancel');
  await page.getByTestId('confirm-cancel').click();
  await shot(page, 'WB-24', 'book-again');
});

test('WB-20 waiting for approval', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 2 * DAY, status: 'pendingApproval' });
  await open(page, `/m/${token}`);
  await shot(page, 'WB-20', 'pending');
});

test('WB-21 change not accepted', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 2 * DAY, declinedMoveMinutes: 3 * DAY });
  await open(page, `/m/${token}`);
  await shot(page, 'WB-21', 'declined-move');
});

test('WB-25, WB-26 and WB-30 after the visit', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: -DAY, status: 'completed', checkIn: true });
  await open(page, `/m/${token}`);
  await shot(page, 'WB-25', 'book-again');
  await open(page, `/m/${token}/checkin`);
  await shot(page, 'WB-30', 'send-checkin');
  await open(page, `/m/${token}/rebook`);
  await shotSlots(page, 'WB-26');
});

// MARK: Health form

async function answerHealth(page: Page): Promise<void> {
  await tap(page, 'answer-pregnant-no');
  await page.getByTestId('answer-allergies-latex').click();
  await tap(page, 'answer-medication-yes');
  await tap(page, 'answer-skinCondition-no');
  await tap(page, 'answer-isotretinoin-no');
}

test('WB-27 and WB-28 health form', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 2 * DAY });
  await open(page, `/m/${token}/form`);
  await shot(page, 'WB-27', 'submit-intake');
  await answerHealth(page);
  await page.getByTestId('submit-intake').click();
  await shot(page, 'WB-28', 'sealed-message');
});

test('WB-29 health form not sent', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 2 * DAY });
  await page.route('**/api/submitSealed', (route) =>
    route.fulfill({ status: 503, contentType: 'application/json', body: JSON.stringify({ error: { status: 'UNAVAILABLE', message: 'TRY_AGAIN' } }) }),
  );
  await open(page, `/m/${token}/form`);
  await answerHealth(page);
  await page.getByTestId('submit-intake').click();
  await expect(page.getByTestId('retry-hint').or(page.getByRole('alert')).first()).toBeVisible();
  await save(page, 'WB-29');
});

// MARK: A form link

test('WB-32 to WB-40 her own form', async ({ page, mock, slugFor }) => {
  test.slow();
  const [single, multiple] = CUSTOM_FORM.questions;
  const option = (of: typeof single, index: number): string => `cl10-option-${of?.options[index]?.id ?? ''}`;
  const next = async (): Promise<void> => {
    await page.getByTestId('cl10-continue').click();
  };
  const { token } = await mock.seedFormLink(slugFor('maria'), 'custom');
  await open(page, `/f/${token}`);
  await shot(page, 'WB-32', 'cl10-intro');
  await page.getByTestId('cl10-start').click();
  await tap(page, option(single, 1));
  await shot(page, 'WB-33', 'cl10-step');
  await next();
  await tap(page, option(multiple, 0));
  await tap(page, option(multiple, 2));
  await shot(page, 'WB-35', 'cl10-step');
  await next();
  await tap(page, 'cl10-option-yes');
  await shot(page, 'WB-36', 'cl10-step');
  await next();
  await page.getByTestId('cl10-answer-number').fill('dois');
  await next();
  await expect(page.getByRole('alert')).toBeVisible();
  await shot(page, 'WB-37', 'cl10-answer-number');
  await page.getByTestId('cl10-answer-number').fill('2,5');
  await next();
  await page.getByTestId('cl10-answer-text').fill('Às vezes fica um pouco vermelho à noite.');
  await shot(page, 'WB-38', 'cl10-answer-text');
  await next();
  await shot(page, 'WB-39', 'cl10-review');
  await page.getByTestId('cl10-send').click();
  await shot(page, 'WB-40', 'form-link-done');
});

test('WB-34 an answer is missing', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seedFormLink(slugFor('maria'), 'custom');
  await open(page, `/f/${token}`);
  await page.getByTestId('cl10-start').click();
  await page.getByTestId('cl10-continue').click();
  await expect(page.getByRole('alert')).toBeVisible();
  await shot(page, 'WB-34', 'cl10-step');
});

test('WB-41 expired form link', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seedFormLink(slugFor('maria'), 'custom', { expired: true });
  await open(page, `/f/${token}`);
  await shot(page, 'WB-41', 'form-link-expired');
});

test('WB-42 answered form link', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seedFormLink(slugFor('maria'), 'custom', { answered: true });
  await open(page, `/f/${token}`);
  await shot(page, 'WB-42', 'form-link-answered');
});

test('WB-73 no connection when she sends', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seedFormLink(slugFor('maria'), 'custom');
  await open(page, `/f/${token}`);
  const option = (question: number, index: number): string => `cl10-option-${CUSTOM_FORM.questions[question]?.options[index]?.id ?? ''}`;
  const next = async (): Promise<void> => {
    await page.getByTestId('cl10-continue').click();
  };
  await page.getByTestId('cl10-start').click();
  await tap(page, option(0, 1));
  await next();
  await tap(page, option(1, 0));
  await next();
  await tap(page, 'cl10-option-no');
  await next();
  await page.getByTestId('cl10-answer-number').fill('2');
  await next();
  await next();
  await expect(page.getByTestId('cl10-review')).toBeVisible();
  await page.route('**/api/submitSealed', (route) => route.abort('internetdisconnected'));
  await page.getByTestId('cl10-send').click();
  await shot(page, 'WB-73', 'retry-hint');
});

test('WB-74 a form link that was turned off', async ({ page }) => {
  await open(page, '/f/AAAAAAAAAAAAAAAAAAAAAA');
  await shot(page, 'WB-74', 'form-link-gone');
});

// MARK: The site

for (const [code, path] of [['WB-43', '/'], ['WB-44', '/help'], ['WB-45', '/privacy'], ['WB-46', '/terms'], ['WB-47', '/accessibility']] as const) {
  test(`${code} ${path}`, async ({ page }) => {
    await open(page, path);
    // A legal text loads after the page; its operator is the last thing to arrive.
    if (!['/', '/help'].includes(path)) await expect(page.locator('main')).toContainText(operator.name);
    await save(page, code);
  });
}

test('WB-48 not found', async ({ page }) => {
  await open(page, '/m');
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await save(page, 'WB-48');
});

test('WB-49 expired visit link', async ({ page, mock, slugFor }) => {
  await open(page, `/m/${await mock.seedExpired(slugFor('maria'))}`);
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await save(page, 'WB-49');
});

// MARK: What each button leads to

test('WB-50 notice, WB-69 her page in English', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}`);
  await page.getByTestId('notice-open').click();
  await shot(page, 'WB-50', 'notice-sheet', true);
  await page.keyboard.press('Escape');
  await page.getByTestId('lang-open').click();
  await page.getByTestId('lang-en').click();
  await expect(page.getByTestId('lang-sheet')).toBeHidden();
  await shot(page, 'WB-69', 'services');
});

test('WB-51 to WB-53 calendar and personal link', async ({ page, mock, slugFor, context }) => {
  test.slow();
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await bookUntilResult(page, slugFor('maria'));
  await expect(page.getByTestId('booking-card')).toBeVisible();
  await page.getByTestId('copy-link').click();
  await expect(page.getByTestId('copy-status')).not.toBeEmpty();
  await shot(page, 'WB-53', 'booking-card');
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 3 * DAY });
  await open(page, `/m/${token}`);
  await page.getByTestId('add-calendar').click();
  await shot(page, 'WB-51', 'calendar-sheet', true);
  await page.getByTestId('ics-download').click();
  await expect(page.getByTestId('calendar-sheet').getByRole('status')).toBeVisible();
  await shot(page, 'WB-52', 'calendar-sheet', true);
});

test('WB-54 she will be there, WB-55 she cannot come', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 3 * DAY });
  await open(page, `/m/${token}`);
  await page.getByTestId('attend-no').click();
  await shot(page, 'WB-55', 'attend-no-text');
  await open(page, `/m/${token}`);
  await page.getByTestId('attend-yes').click();
  await shot(page, 'WB-54', 'attend-thanks');
});

test('WB-56 to WB-59 her data', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 3 * DAY });
  await open(page, `/m/${token}/data`);
  await page.getByTestId('ask-copy').click();
  await shot(page, 'WB-56', 'request-sheet', true);
  await page.getByTestId('request-name').fill(DEFAULTS.name);
  await page.getByTestId('request-phone').fill(DEFAULTS.phone);
  await page.getByTestId('send-request').click();
  await expect(page.getByTestId('request-sheet')).toBeHidden();
  await shot(page, 'WB-58', 'ask-copy');
  await page.getByTestId('ask-delete').click();
  await shot(page, 'WB-57', 'request-sheet', true);
  await page.getByTestId('cancel-request').click();
  await page.locator('details.well summary').click();
  await expect(page.locator('details.well')).toHaveAttribute('open', '');
  await shot(page, 'WB-59', 'ask-copy');
});

test('WB-60 next month, WB-61 another day, WB-62 on the waiting list', async ({ page, slugFor }) => {
  await chooseService(page, slugFor('maria'));
  await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
  const days = page.locator('[data-testid^="day-"]:not(:disabled):not([aria-disabled="true"])');
  await days.nth(1).click();
  await shotSlots(page, 'WB-61');
  await page.getByTestId('cal-next').click();
  await expect(page.getByTestId('cal-prev')).toBeEnabled();
  await expect(page.getByTestId('cal-loading')).toBeHidden();
  await expect(page.locator('[data-testid^="day-2027"]:not(:disabled):not([aria-disabled="true"])').first()).toBeVisible();
  await save(page, 'WB-60');
  await page.getByTestId('waitlist-open').click();
  await page.getByTestId('wait-name').fill(DEFAULTS.name);
  await page.getByTestId('wait-phone').fill(DEFAULTS.phone);
  await page.getByTestId('wait-submit').click();
  await shot(page, 'WB-62', 'waitlist-done', true);
});

test('WB-63 moved', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 3 * DAY });
  await open(page, `/m/${token}/reschedule`);
  await page.locator('[data-testid^="slot-"]').first().click();
  await page.getByTestId('confirm-reschedule').click();
  await shot(page, 'WB-63', 'done-text');
});

test('WB-64 a reaction, WB-65 sent', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: -DAY, status: 'completed', checkIn: true });
  await open(page, `/m/${token}/checkin`);
  await tap(page, 'feeling-reaction');
  await shot(page, 'WB-64', 'send-checkin');
  await page.getByTestId('send-checkin').click();
  await shot(page, 'WB-65', 'checkin-reply');
});

test('WB-66 booked again', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: -DAY, status: 'completed' });
  await open(page, `/m/${token}/rebook`);
  await page.locator('[data-testid^="slot-"]').first().click();
  await page.getByTestId('rebook').click();
  await shot(page, 'WB-66', 'done-text');
});

test('WB-67 code to find, WB-68 found', async ({ page, mock, slugFor }) => {
  const slug = slugFor('maria');
  await mock.seed({ slug, startsInMinutes: 3 * DAY, email: DEFAULTS.email });
  await open(page, `/${slug}/find`);
  await page.getByTestId('email').fill(DEFAULTS.email);
  await page.getByTestId('send-code').click();
  await expect(page.getByTestId('find')).toBeVisible();
  await shot(page, 'WB-67', 'find');
  await page.getByTestId('code').fill(EMAIL_CODE);
  await page.getByTestId('find').click();
  await shot(page, 'WB-68', 'found-count');
});

test('WB-70 at her home', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria-both')}/service`);
  await tap(page, 'where-home');
  await shot(page, 'WB-70', 'where-note');
});
