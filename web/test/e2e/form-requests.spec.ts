// F3: the client's side of photo and file requests and of a consent by link (forms plan C, D and G; canvas 12.3 and
// 13; D188, D191), through real form links (`/f/{token}`) on the mock server, which opens each envelope as her phone
// would. What is proved here: photos leave smaller and without metadata, each in its own envelope, before the answer,
// which lists them; one failed item is tried again on its own and what went is never sent twice; a slow network still
// gets everything through, one at a time; the authorization box stops the send; the consent page asks for what it
// must, for a client and for a guardian, with a finger signature (or the typed name), takes the selfie from the front
// camera only, and seals one `consentSignature`; Arabic reads right to left with no overflow.

import AxeBuilder from '@axe-core/playwright';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import type { Page } from '@playwright/test';

import { AUTHORIZATION_TEXT_VERSION } from '../../src/routes/form/customForm';
import { CONSENT } from '../mock-server/fixtures';
import { expect, noHorizontalScroll, open, tap, test, type Guard, type InboxItem, type Mock } from './support';

/**
 * The page's English words, read from the catalog with their placeholders filled, so a copy pass that changes the
 * words (LANG-51) never breaks what the test proves. A plural takes `count`.
 */
const EN = JSON.parse(readFileSync(new URL('../../src/i18n/en.json', import.meta.url), 'utf8')) as Record<string, unknown>;

function words(key: string, params: Record<string, string | number> = {}): string {
  const message = EN[key];
  const plural = message as Record<string, string> | undefined;
  const form = typeof message === 'string' ? message : params['count'] === 1 ? plural?.['one'] : plural?.['other'];
  if (form === undefined) throw new Error(`no English string ${key}`);
  return form.replace(/\{(\w+)\}/g, (placeholder, name: string) => String(params[name] ?? placeholder));
}

// A camera writes its metadata (place, device) into the file. This marker stands in for it: it must never leave.
const SECRET_PLACE = 'GPS-SECRET-PLACE-91c2';

/** A JPEG drawn in the page, with an XMP segment carrying SECRET_PLACE, as a phone photo has. */
async function cameraPhoto(page: Page, width: number, height: number, color = '#b0413e'): Promise<Buffer> {
  const base64 = await page.evaluate(
    ({ width: w, height: h, color: fill }) => {
      const canvas = document.createElement('canvas');
      canvas.width = w;
      canvas.height = h;
      const context = canvas.getContext('2d');
      if (context === null) throw new Error('no canvas');
      context.fillStyle = fill;
      context.fillRect(0, 0, w, h);
      context.fillStyle = '#3e8e5a';
      context.fillRect(0, h / 3, w, h / 3);
      return canvas.toDataURL('image/jpeg', 0.9).split(',')[1] ?? '';
    },
    { width, height, color },
  );
  const jpeg = Buffer.from(base64, 'base64');
  const xmp = Buffer.from(`http://ns.adobe.com/xap/1.0/\0<x:xmpmeta>${SECRET_PLACE}</x:xmpmeta>`, 'latin1');
  const length = Buffer.alloc(2);
  length.writeUInt16BE(xmp.length + 2);
  return Buffer.concat([jpeg.subarray(0, 2), Buffer.from([0xff, 0xe1]), length, xmp, jpeg.subarray(2)]);
}

function jpegSize(bytes: Buffer): { width: number; height: number } {
  let at = 2;
  while (at + 9 < bytes.length) {
    const marker = bytes[at + 1] ?? 0;
    if (marker >= 0xc0 && marker <= 0xc3) return { height: bytes.readUInt16BE(at + 5), width: bytes.readUInt16BE(at + 7) };
    at += 2 + bytes.readUInt16BE(at + 2);
  }
  throw new Error('no frame header');
}

function metadataSegments(bytes: Buffer): number[] {
  const found: number[] = [];
  let at = 2;
  while (at + 4 < bytes.length) {
    const marker = bytes[at + 1] ?? 0;
    if (marker === 0xda) break;
    if (marker >= 0xe1 && marker <= 0xef) found.push(marker);
    at += 2 + bytes.readUInt16BE(at + 2);
  }
  return found;
}

const PDF = Buffer.from('%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\ntrailer << /Root 1 0 R >>\n%%EOF\n', 'latin1');
const NOTE = 'NOTE-IN-WORDS-7f3a';

async function addPhotos(page: Page, count: number): Promise<void> {
  const files = [];
  for (let index = 0; index < count; index += 1) files.push({ name: `IMG_00${String(index)}.jpg`, mimeType: 'image/jpeg', buffer: await cameraPhoto(page, 3000, 2000) });
  await page.getByTestId('req-photo-input').setInputFiles(files);
  await expect(page.locator('.req-thumb img')).toHaveCount(count);
}

async function openLink(page: Page, mock: Mock, slug: string, kind: 'requests' | 'consent' | 'signed', state: { selfie?: boolean; visit?: boolean } = {}): Promise<{ token: string; linkId: string }> {
  const link = await mock.seedFormLink(slug, kind, state);
  await open(page, `/f/${link.token}`);
  return link;
}

/**
 * From the first page to "Send": two photos, the files given (if any), and a note in words. One part only, so there is
 * no review (D224, W6a): the last question carries the authorization and "Send".
 */
async function answerRequests(page: Page, files: { name: string; mimeType: string; buffer: Buffer }[] = []): Promise<void> {
  await addPhotos(page, 2);
  await page.getByTestId('cl10-continue').click();
  if (files.length > 0) await page.getByTestId('req-file-input').setInputFiles(files);
  await page.getByTestId('cl10-continue').click();
  await page.getByTestId('cl10-answer-text').fill(NOTE);
  await expect(page.getByTestId('cl10-send')).toBeVisible();
  await expect(page.getByTestId('cl10-review')).toHaveCount(0);
}

/** The envelopes the page posted, in order, with their kind and item id. */
function posted(guard: Guard): { kind: string; itemId: string }[] {
  return guard.requests
    .filter((request) => request.method === 'POST' && request.url.endsWith('/api/submitSealed'))
    .map((request) => (JSON.parse(request.body ?? '{}') as { data: { envelope: { kind: string; itemId: string } } }).data.envelope);
}

function ofKind(items: InboxItem[], kind: string): InboxItem[] {
  return items.filter((item) => item.kind === kind);
}

function bytesOf(item: InboxItem | undefined): Buffer {
  return Buffer.from(String(item?.payload['data'] ?? ''), 'base64');
}

/** Fails the `which`-th distinct envelope of `kind` while `cut()` says so; counts every try per item id. */
async function cutOne(page: Page, kind: string, which: number, cut: () => boolean): Promise<Map<string, number>> {
  const tries = new Map<string, number>();
  const order: string[] = [];
  await page.route('**/api/submitSealed', async (route, request) => {
    const envelope = (JSON.parse(request.postData() ?? '{}') as { data: { envelope: { kind: string; itemId: string } } }).data.envelope;
    if (envelope.kind === kind) {
      tries.set(envelope.itemId, (tries.get(envelope.itemId) ?? 0) + 1);
      if (!order.includes(envelope.itemId)) order.push(envelope.itemId);
      if (cut() && order.indexOf(envelope.itemId) === which) {
        await route.abort('internetdisconnected');
        return;
      }
    }
    await route.continue();
  });
  return tries;
}

async function settled(page: Page): Promise<void> {
  // Colors are measured on the settled page, as in a11y.spec: no entrance fade half-way.
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.evaluate(() => Promise.all(document.getAnimations().map((animation) => animation.finished.catch(() => undefined))));
}

async function axe(page: Page): Promise<string[]> {
  await settled(page);
  const results = await new AxeBuilder({ page }).include('main').analyze();
  return results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`);
}

test.describe('photo and file requests on a form link', () => {
  test('photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    await openLink(page, mock, slug, 'requests', { visit: true });
    await expect(page.getByTestId('cl10-intro')).toBeVisible();
    await expect(page.getByTestId('cl10-visit')).toContainText('December 10');

    // D224 (W1): the first page is the first question. D199: how to take them, in her words, under the step's title.
    await expect(page.getByTestId('req-photo-details')).toHaveText('From the front and from each side, in daylight');
    await expect(page.getByTestId('req-photo-tip')).toBeVisible();
    // Required: one photo at least before "Continue".
    await page.getByTestId('cl10-continue').click();
    await expect(page.getByTestId('req-photo-error')).toContainText(words('cl10.req.photo.missing', { count: 1 }));
    await addPhotos(page, 2);
    await expect(page.getByTestId('req-photo-count')).toHaveText(words('cl10.req.photo.count', { current: 2, count: 2 }));
    // Two asked for: the tile to add more is gone.
    await expect(page.getByTestId('req-photo-add')).toHaveCount(0);
    await page.getByTestId('cl10-continue').click();

    const input = page.getByTestId('req-file-input');
    await input.setInputFiles({ name: 'notes.docx', mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', buffer: Buffer.from('PK') });
    await expect(page.getByTestId('req-file-notice')).toHaveText(words('cl10.req.file.type', { file: 'notes.docx' }));
    await input.setInputFiles({ name: 'big.pdf', mimeType: 'application/pdf', buffer: Buffer.alloc(10 * 1024 * 1024 + 1) });
    await expect(page.getByTestId('req-file-notice')).toHaveText(words('cl10.req.file.size', { file: 'big.pdf' }));
    await input.setInputFiles([
      { name: 'blood-test.pdf', mimeType: 'application/pdf', buffer: PDF },
      { name: 'report.jpg', mimeType: 'image/jpeg', buffer: await cameraPhoto(page, 1200, 1600) },
    ]);
    await expect(page.getByTestId('req-file-row-0')).toContainText('blood-test.pdf');
    await expect(page.getByTestId('req-file-row-1')).toContainText('report.jpg');
    await page.getByTestId('cl10-continue').click();
    await page.getByTestId('cl10-answer-text').fill(NOTE);
    // One part: no review; the authorization sits on the last question (W6a).
    await expect(page.getByTestId('cl10-review')).toHaveCount(0);
    // Unticked at the start; without it, nothing leaves.
    // The last sentence, which names no one: Bello Hub cannot open them.
    await expect(page.getByTestId('req-auth')).toContainText(words('cl10.req.auth.text').split('. ').at(-1) ?? '');
    await expect(page.getByTestId('req-auth-box')).not.toBeChecked();
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('req-auth')).toContainText(words('cl10.req.auth.err'));
    expect(posted(guard)).toHaveLength(0);

    await tap(page, 'req-auth-box');
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    // The way back to her chat (D179), with no words of the form in it.
    await expect(page.getByTestId('cl10-back-to-chat')).toHaveAttribute('href', 'https://wa.me/5511912345678?text=');

    // One envelope per item, then the answer, each once.
    expect(posted(guard).map((envelope) => envelope.kind)).toEqual(['formPhoto', 'formPhoto', 'formFile', 'formFile', 'form']);
    const inbox = await mock.inbox(slug);
    const photos = ofKind(inbox, 'formPhoto');
    expect(photos.map((item) => [item.payload['index'], item.payload['purpose'], item.payload['contentType']])).toEqual([
      [0, 'before', 'image/jpeg'],
      [1, 'before', 'image/jpeg'],
    ]);
    for (const item of photos) {
      const photo = bytesOf(item);
      expect(Math.max(...Object.values(jpegSize(photo)))).toBe(2048);
      expect(metadataSegments(photo)).toEqual([]);
      expect(photo.includes(SECRET_PLACE)).toBe(false);
    }
    const files = ofKind(inbox, 'formFile');
    expect(files.map((item) => [item.payload['index'], item.payload['fileName'], item.payload['contentType']])).toEqual([
      [0, 'blood-test.pdf', 'application/pdf'],
      [1, 'report.jpg', 'image/jpeg'],
    ]);
    // The PDF as it was; the picture re-encoded, with no metadata.
    expect(bytesOf(files[0]).equals(PDF)).toBe(true);
    expect(metadataSegments(bytesOf(files[1]))).toEqual([]);
    const answer = ofKind(inbox, 'form')[0];
    expect(answer?.payload['items']).toEqual([...photos, ...files].map((item) => ({ itemId: item.itemId, questionID: item.payload['questionID'], kind: item.kind === 'formPhoto' ? 'photo' : 'file' })));
    expect(answer?.payload['authorization']).toMatchObject({ textVersion: AUTHORIZATION_TEXT_VERSION });
    expect(JSON.stringify(answer?.payload['answers'])).toContain(NOTE);
    for (const request of guard.requests) expect(request.body ?? '').not.toContain(SECRET_PLACE);
  });

  test('one failed photo is tried again on its own; what went is never sent twice @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    let cut = true;
    const tries = await cutOne(page, 'formPhoto', 1, () => cut);
    await openLink(page, mock, slug, 'requests');
    await answerRequests(page, [{ name: 'blood-test.pdf', mimeType: 'application/pdf', buffer: PDF }]);
    await tap(page, 'req-auth-box');
    await page.getByTestId('cl10-send').click();

    const rows = page.locator('[data-testid^="req-upload-"][data-status]');
    await expect(rows).toHaveCount(3);
    await expect(rows.nth(1)).toHaveAttribute('data-status', 'failed', { timeout: 20_000 });
    await expect(rows.nth(0)).toHaveAttribute('data-status', 'sent');
    await expect(rows.nth(2)).toHaveAttribute('data-status', 'sent');
    await expect(rows.nth(1)).toContainText('Not sent');
    await expect(page.getByTestId('req-upload-progress')).toHaveText('Sent: 2 of 3');
    // Nothing answered yet: the answer waits for every item.
    expect(ofKind(await mock.inbox(slug), 'form')).toHaveLength(0);
    // The failing one was tried by itself a few times before it waited for her, with the same sealed envelope.
    const counts = [...tries.values()];
    expect(counts.sort()).toEqual([1, 3]);

    cut = false;
    await rows.nth(1).locator('[data-testid^="req-retry-"]').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    expect([...tries.values()].sort()).toEqual([1, 4]);
    const inbox = await mock.inbox(slug);
    expect(ofKind(inbox, 'formPhoto')).toHaveLength(2);
    expect(ofKind(inbox, 'formFile')).toHaveLength(1);
    expect(ofKind(inbox, 'form')[0]?.payload['items']).toHaveLength(3);
  });

  test('a slow network gets every item through, one at a time, saying what it is doing', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    let inFlight = 0;
    let most = 0;
    await page.route('**/api/submitSealed', async (route) => {
      inFlight += 1;
      most = Math.max(most, inFlight);
      await new Promise((resolve) => setTimeout(resolve, 1200));
      inFlight -= 1;
      await route.continue();
    });
    await openLink(page, mock, slug, 'requests');
    await answerRequests(page);
    await tap(page, 'req-auth-box');
    await page.getByTestId('cl10-send').click();
    await expect(page.locator('[data-status="sending"]')).toHaveCount(1);
    await expect(page.locator('[data-status="sending"]')).toContainText('Sending…');
    await expect(page.getByTestId('form-link-done')).toBeVisible({ timeout: 20_000 });
    expect(most).toBe(1);
  });

  test('removing a photo gives the tile back, focused; the steps and the last one with "Send" pass axe', async ({ page, mock, slugFor }) => {
    await openLink(page, mock, slugFor('maria'), 'requests');
    await addPhotos(page, 2);
    await page.getByTestId('req-photo-remove-0').click();
    await expect(page.locator('.req-thumb img')).toHaveCount(1);
    await expect(page.getByTestId('req-photo-add')).toBeFocused();
    await expect(page.getByTestId('req-photo-remove-0')).toHaveAttribute('aria-label', 'Remove photo 1');
    expect(await axe(page)).toEqual([]);
    await page.getByTestId('cl10-continue').click();
    await page.getByTestId('cl10-continue').click();
    await expect(page.getByTestId('req-auth')).toBeVisible();
    expect(await axe(page)).toEqual([]);
  });

  test('without a WhatsApp number there is no way back to a chat', async ({ page, mock, slugFor }) => {
    await openLink(page, mock, slugFor('maria-nowa'), 'requests');
    await answerRequests(page);
    await tap(page, 'req-auth-box');
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    await expect(page.getByTestId('cl10-back-to-chat')).toHaveCount(0);
  });
});

/** Draws a signature across the pad with the mouse (a finger on a phone takes the same path). */
async function drawSignature(page: Page): Promise<void> {
  const pad = page.getByTestId('cl11-signature-pad');
  await pad.scrollIntoViewIfNeeded();
  const box = await pad.boundingBox();
  if (box === null) throw new Error('no pad');
  await page.mouse.move(box.x + box.width * 0.15, box.y + box.height * 0.6);
  await page.mouse.down();
  for (let step = 1; step <= 12; step += 1) await page.mouse.move(box.x + box.width * (0.15 + step * 0.05), box.y + box.height * (0.6 - (step % 2) * 0.25));
  await page.mouse.up();
}

/** From the page's signature row to its own screen, a drawing (or her typed name), and "Done". */
async function signOnScreen(page: Page, how: 'drawn' | 'typed' = 'drawn'): Promise<void> {
  await page.getByTestId('cl11-signature-row').click();
  await expect(page.getByTestId('cl11-signature-screen')).toBeVisible();
  if (how === 'typed') await page.getByTestId('cl11-signature-mode').click();
  else await drawSignature(page);
  await page.getByTestId('cl11-signature-done').click();
}

/** The signature screen fits the window: no scroll either way. */
async function expectNoScroll(page: Page): Promise<void> {
  const sizes = await page.evaluate(() => ({ scroll: document.documentElement.scrollHeight, view: window.innerHeight, wide: document.documentElement.scrollWidth, width: window.innerWidth }));
  expect(sizes.scroll).toBeLessThanOrEqual(sizes.view);
  expect(sizes.wide).toBeLessThanOrEqual(sizes.width);
}

/** getUserMedia answered by a moving canvas (a stand-in front camera), or refused. */
async function fakeCamera(page: Page, mode: 'front' | 'denied'): Promise<void> {
  await page.addInitScript((how) => {
    const devices = navigator.mediaDevices as MediaDevices | undefined;
    if (devices === undefined) return;
    (window as unknown as { __cameraAsks: unknown[] }).__cameraAsks = [];
    // Defined on the prototype: WebKit does not let a page assign the method on the instance.
    const fake = (constraints?: MediaStreamConstraints): Promise<MediaStream> => {
      (window as unknown as { __cameraAsks: unknown[] }).__cameraAsks.push(constraints);
      if (how === 'denied') return Promise.reject(new DOMException('denied', 'NotAllowedError'));
      const canvas = document.createElement('canvas');
      canvas.width = 640;
      canvas.height = 480;
      const context = canvas.getContext('2d');
      let frame = 0;
      setInterval(() => {
        frame += 1;
        if (context === null) return;
        context.fillStyle = frame % 2 === 0 ? '#c08060' : '#c08061';
        context.fillRect(0, 0, 640, 480);
      }, 50);
      return Promise.resolve(canvas.captureStream(20));
    };
    Object.defineProperty(Object.getPrototypeOf(devices) as object, 'getUserMedia', { value: fake, configurable: true, writable: true });
  }, mode);
}

const HASH = createHash('sha256').update(CONSENT.text, 'utf8').digest('hex');

async function signature(mock: Mock, slug: string): Promise<Record<string, unknown>> {
  const items = ofKind(await mock.inbox(slug), 'consentSignature');
  expect(items).toHaveLength(1);
  return items[0]?.payload ?? {};
}

function pngSize(base64: unknown): [number, number] {
  const png = Buffer.from(String(base64), 'base64');
  expect(png.subarray(1, 4).toString('latin1')).toBe('PNG');
  return [png.readUInt32BE(16), png.readUInt32BE(20)];
}

test.describe('the booking never asks for a signature (D235, W10a)', () => {
  test('the health form of a booking ends on the thanks, with no consent step after it', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * 60 });
    await open(page, `/m/${token}/form`);
    await tap(page, 'answer-pregnant-no');
    await page.getByTestId('answer-allergies-latex').click();
    await tap(page, 'answer-medication-no');
    await tap(page, 'answer-skinCondition-no');
    await tap(page, 'answer-isotretinoin-no');
    await page.getByTestId('submit-intake').click();
    await expect(page.getByTestId('sealed-message')).toBeVisible();
    await expect(page.getByTestId('back-to-appointment')).toBeVisible();
    await expect(page.getByTestId('cl11-text')).toHaveCount(0);
  });
});

test.describe('a consent by link (D223: one page, the signature on its own screen)', () => {
  test('"Sign" says what is missing; the signature screen takes a drawing, not a tap; one signature is sealed with the hash of her words @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await openLink(page, mock, slug, 'consent', { visit: true });
    await expect(page.getByTestId('cl11-text')).toContainText('microneedling can leave the skin red');
    await expect(page.getByTestId('cl10-visit')).toContainText('December 10');
    await expect(page.getByTestId('cl11-version')).toBeVisible();
    await expect(page.getByTestId('cl11-agree')).not.toBeChecked();
    await expect(page.getByTestId('cl11-signature-row')).toContainText(words('cl11.sign.row'));

    // Dimmed, still focusable, with one line of what is missing.
    const sign = page.getByTestId('cl11-sign');
    await expect(sign).toHaveAttribute('aria-disabled', 'true');
    for (const key of ['cl11.missing.name', 'cl11.missing.agree', 'cl11.missing.signature']) await expect(page.getByTestId('cl11-missing')).toContainText(words(key));
    await expect(sign).toHaveAttribute('aria-describedby', 'cl11-missing');
    // Dimmed, not disabled: a tap still answers (Playwright waits for "enabled", so it is forced, as a finger is).
    await sign.click({ force: true });
    // Focus goes to the first thing missing, in the page's order: the tick comes before the name.
    await expect(page.getByTestId('cl11-agree')).toBeFocused();
    await expect(page.locator('main')).toContainText(words('cl11.err.name'));
    await expect(page.locator('main')).toContainText(words('cl11.err.agree'));
    await expect(page.getByTestId('cl11-signature-error')).toHaveText(words('cl11.err.signature'));
    await expect(page.getByTestId('form-link-done')).toHaveCount(0);

    // One word is not a full name.
    await page.getByTestId('cl11-signer-name').fill('Ana');
    await tap(page, 'cl11-agree');
    await page.getByTestId('cl11-signature-row').click();
    await expect(page.getByTestId('cl11-signature-screen')).toBeVisible();
    await expect(page.locator('#page-title')).toBeFocused();
    await expect(page.getByTestId('cl11-signature-name')).toHaveText('Ana');
    // A tap is not a signature: "Done" stays dimmed and says so.
    const pad = page.getByTestId('cl11-signature-pad');
    const box = await pad.boundingBox();
    await page.mouse.click((box?.x ?? 0) + 20, (box?.y ?? 0) + 20);
    await expect(page.getByTestId('cl11-signature-done')).toHaveAttribute('aria-disabled', 'true');
    await page.getByTestId('cl11-signature-done').click({ force: true });
    await expect(page.getByTestId('cl11-signature-missing')).toHaveText(words('cl11.err.signature'));
    await page.getByTestId('cl11-signature-clear').click();
    await drawSignature(page);
    await expect(pad).toHaveAttribute('data-signed', 'true');
    await page.getByTestId('cl11-signature-done').click();

    // Back on the page: the signature as a row with "Redo"; "Cancel" on the screen keeps it as it was.
    await expect(page.getByTestId('cl11-signed-rows')).toBeVisible();
    await page.getByTestId('cl11-signature-redo').click();
    await expect(pad).toHaveAttribute('data-signed', 'true');
    await page.getByTestId('cl11-signature-clear').click();
    await page.getByTestId('cl11-signature-cancel').click();
    await expect(page.getByTestId('cl11-signed-rows')).toBeVisible();
    await expect(page.getByTestId('cl11-missing')).toHaveText(words('cl11.missing', { list: words('cl11.missing.name') }));
    await sign.click({ force: true });
    await expect(page.locator('main')).toContainText(words('cl11.err.name'));
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await expect(page.getByTestId('cl11-missing')).toHaveCount(0);
    await expect(sign).not.toHaveAttribute('aria-disabled', 'true');
    await sign.click();

    await expect(page.getByTestId('form-link-done')).toContainText(words('cl11.done.title'));
    await expect(page.getByTestId('cl10-back-to-chat')).toBeVisible();
    const signed = await signature(mock, slug);
    expect(signed).toMatchObject({ schema: 1, consentID: CONSENT.consentID, version: 2, textHash: HASH, signedName: 'Ana Souza', localeId: 'en' });
    expect(signed['guardian']).toBeUndefined();
    expect(signed['selfieJpeg']).toBeUndefined();
    // The picture sealed with it: a 900 by 300 PNG.
    expect(pngSize(signed['signaturePng'])).toEqual([900, 300]);
  });

  test('a guardian signs for someone under 18, and says who they are (canvas 12.3)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await openLink(page, mock, slug, 'consent');
    await tap(page, 'cl11-who-minor');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await expect(page.getByTestId('cl11-agree').locator('xpath=..')).toContainText(words('cl11.agreeGuardian'));
    await signOnScreen(page);
    await expect(page.getByTestId('cl11-missing')).toContainText(words('cl11.missing.relation'));
    await page.getByTestId('cl11-sign').click({ force: true });
    await expect(page.locator('main')).toContainText(words('cl11.err.relation'));
    await tap(page, 'cl11-relation-mother');
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    expect(await signature(mock, slug)).toMatchObject({ signedName: 'Ana Souza', guardian: { name: 'Ana Souza', relation: 'mother' } });
  });

  test('anyone who cannot draw signs with the typed name, which stays required', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await openLink(page, mock, slug, 'consent');
    await page.getByTestId('cl11-signature-row').click();
    await page.getByTestId('cl11-signature-mode').click();
    await expect(page.getByTestId('cl11-signature-typed')).toContainText(words('cl11.sign.typedEmpty'));
    await page.getByTestId('cl11-signature-done').click({ force: true });
    await expect(page.getByTestId('cl11-signature-missing')).toHaveText(words('cl11.err.name'));
    await page.getByTestId('cl11-signature-cancel').click();
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await signOnScreen(page, 'typed');
    expect(await axe(page)).toEqual([]);
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    // Her typed name is drawn as the signature's picture: the copy always has one.
    expect(pngSize((await signature(mock, slug))['signaturePng'])).toEqual([900, 300]);
  });

  test('the signed page offers her own copy, made in the browser and printed as a PDF, never sent (W7f, W7g)', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    await openLink(page, mock, slug, 'consent');
    await page.evaluate(() => {
      window.print = () => { (window as unknown as { __printed: number }).__printed = ((window as unknown as { __printed?: number }).__printed ?? 0) + 1; };
    });
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await signOnScreen(page, 'typed');
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    const before = guard.requests.length;
    await page.getByTestId('consent-copy-save').click();
    expect(await page.evaluate(() => (window as unknown as { __printed?: number }).__printed)).toBe(1);
    // The copy is a child of <body>, hidden on screen: her words, the tick, her name and the time she signed.
    const copy = page.locator('body > .print-copy');
    await expect(copy).toBeHidden();
    await expect(copy).toContainText(CONSENT.title);
    await expect(copy).toContainText(words('cl11.agree'));
    await expect(copy).toContainText('Signed by Ana Souza on');
    await expect(copy.locator('img')).toHaveCount(1);
    // Printing it asks the server nothing.
    expect(guard.requests.slice(before).filter((request) => request.url.includes('/api/'))).toEqual([]);
    await page.emulateMedia({ media: 'print' });
    await expect(copy).toBeVisible();
    await expect(page.getByTestId('form-link-done')).toBeHidden();
  });

  test('a failed send keeps the same sealed signature for the next try, so she signs once', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    let cut = true;
    const tries = await cutOne(page, 'consentSignature', 0, () => cut);
    await openLink(page, mock, slug, 'consent');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await signOnScreen(page);
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('retry-hint')).toBeVisible();
    cut = false;
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    // One envelope, sent twice with the same id.
    expect([...tries.values()]).toEqual([2]);
    await signature(mock, slug);
  });

  test('the selfie comes right after the signature, from the front camera only; the page then shows both with Redo (D191)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await fakeCamera(page, 'front');
    await openLink(page, mock, slug, 'consent', { selfie: true });
    await expect(page.getByTestId('cl11-signature-row')).toContainText(words('cl11.sign.rowSelfie'));
    await page.getByTestId('cl11-signer-name').fill('Marina Costa');
    await tap(page, 'cl11-agree');
    await signOnScreen(page);
    await expect(page.getByTestId('cl11-selfie')).toContainText('So Maria knows it was you who signed.');
    // No way to pick a picture: there is no file input while the camera works.
    await expect(page.locator('input[type="file"]')).toHaveCount(0);
    // Back skips the signature screen: the page, signed, with the selfie still to take.
    await page.goBack();
    await expect(page.getByTestId('cl11-signed-rows')).toBeVisible();
    await expect(page.getByTestId('cl11-missing')).toHaveText(words('cl11.missing', { list: words('cl11.missing.selfie') }));
    await page.getByTestId('cl11-sign').click({ force: true });
    await expect(page.getByTestId('cl11-selfie-error')).toHaveText(words('cl11.err.selfie'));
    await page.getByTestId('cl11-selfie-row').click();

    await page.getByTestId('cl11-selfie-start').click();
    await expect(page.getByTestId('cl11-selfie-video')).toBeVisible();
    const asks = await page.evaluate(() => (window as unknown as { __cameraAsks: MediaStreamConstraints[] }).__cameraAsks);
    expect(asks).toEqual([{ audio: false, video: { facingMode: 'user', width: { ideal: 1280 }, height: { ideal: 1280 } } }]);
    // "Take" waits for the camera's first frame.
    await expect(page.getByTestId('cl11-selfie-take')).not.toHaveAttribute('aria-busy', 'true');
    await page.getByTestId('cl11-selfie-take').click();
    await expect(page.getByTestId('cl11-selfie-image')).toBeVisible();
    await expect(page.getByTestId('cl11-selfie-video')).toHaveCount(0);
    await expect(page.getByTestId('cl11-selfie-redo')).toBeVisible();
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();

    const selfie = Buffer.from(String((await signature(mock, slug))['selfieJpeg']), 'base64');
    expect(jpegSize(selfie)).toEqual({ width: 480, height: 480 });
    expect(metadataSegments(selfie)).toEqual([]);
  });

  test('a blocked camera says how to allow it, offers Try again and the camera app, whose photo is the selfie', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await fakeCamera(page, 'denied');
    await openLink(page, mock, slug, 'consent', { selfie: true });
    await page.getByTestId('cl11-signer-name').fill('Marina Costa');
    await tap(page, 'cl11-agree');
    await signOnScreen(page);
    await page.getByTestId('cl11-selfie-start').click();
    const help = page.getByTestId('cl11-camera-help');
    await expect(help).toHaveAttribute('data-problem', 'denied');
    await expect(help).toContainText(words('cl11.camera.title'));
    await expect(page.getByTestId('cl11-camera-retry')).toBeVisible();
    await expect(page.getByTestId('cl11-camera-app')).toBeVisible();
    // The phone's own camera, front first, with no permission for the site.
    const input = page.getByTestId('cl11-camera-input');
    await expect(input).toHaveAttribute('capture', 'user');
    await expect(input).toHaveAttribute('accept', 'image/*');
    expect(await axe(page)).toEqual([]);
    await input.setInputFiles({ name: 'IMG_0001.jpg', mimeType: 'image/jpeg', buffer: await cameraPhoto(page, 3000, 2000) });
    await expect(page.getByTestId('cl11-selfie-image')).toBeVisible();
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    const selfie = Buffer.from(String((await signature(mock, slug))['selfieJpeg']), 'base64');
    expect(jpegSize(selfie)).toEqual({ width: 720, height: 720 });
    expect(metadataSegments(selfie)).toEqual([]);
    expect(selfie.includes(SECRET_PLACE)).toBe(false);
  });

  test('leaving with something written or drawn asks first, as her own form does; Back goes to the step before', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seedFormLink(slugFor('maria'), 'consent', { selfie: true });
    await open(page, '/help');
    await open(page, `/f/${token}`);
    await page.getByTestId('cl11-signer-name').fill('Marina Costa');
    await tap(page, 'cl11-agree');
    await page.getByTestId('cl11-signature-row').click();
    // Back from the signature screen: the page, with everything still there.
    await page.goBack();
    await expect(page.getByTestId('cl11-signer-name')).toHaveValue('Marina Costa');
    await signOnScreen(page);
    await expect(page.getByTestId('cl11-selfie')).toBeVisible();
    await page.goBack();
    await expect(page.getByTestId('cl11-signed-rows')).toBeVisible();
    await page.goBack();
    const sheet = page.getByTestId('form-leave');
    await expect(sheet).toBeVisible();
    await page.getByTestId('form-leave-stay').click();
    await expect(sheet).toBeHidden();
    await expect(page.getByTestId('cl11-signer-name')).toHaveValue('Marina Costa');
    await expect(page.getByTestId('cl11-signed-rows')).toBeVisible();
    await page.goBack();
    await expect(sheet).toBeVisible();
    await page.getByTestId('form-leave-go').click();
    await page.waitForURL('**/help');
  });

  test('with nothing written, Back leaves without asking', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seedFormLink(slugFor('maria'), 'consent');
    await open(page, '/help');
    await open(page, `/f/${token}`);
    await expect(page.getByTestId('cl11-text')).toBeVisible();
    await page.goBack();
    await page.waitForURL('**/help');
  });

  test.describe('on a computer', () => {
    test.use({ hasTouch: false, isMobile: false, viewport: { width: 1280, height: 800 } });

    test('offers a code to open the page on a phone, and this computer\'s camera too', async ({ page, mock, slugFor }) => {
      await fakeCamera(page, 'front');
      const link = await openLink(page, mock, slugFor('maria'), 'consent', { selfie: true });
      await page.getByTestId('cl11-signer-name').fill('Marina Costa');
      await tap(page, 'cl11-agree');
      await signOnScreen(page);
      await expect(page.getByTestId('cl11-phone')).toBeVisible();
      await expect(page.getByTestId('cl11-qr')).toHaveAttribute('aria-label', 'QR code that opens this page on a phone');
      await expect(page.getByTestId('cl11-phone')).toContainText(`/f/${link.token}`);
      await expect(page.getByTestId('cl11-selfie-start')).toHaveText("Use this computer's camera");
    });
  });
});

test.describe('a consent as her own document (D227: pages, initials, image use)', () => {
  test('the pages show as pictures, each page is initialled, the image use is a separate tick, and both are sealed @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const link = await mock.seedFormLink(slug, 'consent', { document: true });
    await open(page, `/f/${link.token}`);
    await expect(page.getByTestId('cl11-text')).toHaveCount(0);
    await expect(page.getByTestId('cl11-page-0').locator('img')).toHaveAttribute('alt', words('cl11.page', { n: 1, total: 2 }));
    await expect(page.getByTestId('cl11-page-1').locator('img')).toBeVisible();
    await expect(page.getByTestId('cl11-image-use')).not.toBeChecked();

    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await signOnScreen(page);
    // The initials are still missing: "Sign" stays dimmed and says so; a press takes her to the first page left.
    await expect(page.getByTestId('cl11-missing')).toContainText(words('cl11.missing.initials'));
    await page.getByTestId('cl11-sign').click({ force: true });
    await expect(page.getByTestId('cl11-initial-0')).toBeFocused();

    await page.getByTestId('cl11-initial-0').click();
    await expect(page.getByTestId('cl11-initial-0')).toHaveAttribute('aria-pressed', 'true');
    await page.getByTestId('cl11-initial-1').click();
    await expect(page.getByTestId('cl11-missing')).toHaveCount(0);
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();

    const sealed = await signature(mock, slug);
    expect(sealed['initials']).toEqual([expect.objectContaining({ page: 0 }), expect.objectContaining({ page: 1 })]);
    // She signed without the image use: it travels as "no", never left out.
    expect(sealed['imageUse']).toBe(false);
  });

  test('a page that did not load offers Try again on its own, and the image-use tick travels as yes', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    let failFirst = true;
    await page.route('**/api/getConsentPage', async (route, request) => {
      const body = JSON.parse(request.postData() ?? '{}') as { data?: { page?: number } };
      if (failFirst && body.data?.page === 1) {
        failFirst = false;
        await route.abort();
        return;
      }
      await route.continue();
    });
    const link = await mock.seedFormLink(slug, 'consent', { document: true });
    await open(page, `/f/${link.token}`);
    await expect(page.getByTestId('cl11-page-0').locator('img')).toBeVisible();
    await page.getByTestId('cl11-page-retry-1').click();
    await expect(page.getByTestId('cl11-page-1').locator('img')).toBeVisible();

    await page.getByTestId('cl11-initial-0').click();
    await page.getByTestId('cl11-initial-1').click();
    await tap(page, 'cl11-image-use');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await signOnScreen(page, 'typed');
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    expect((await signature(mock, slug))['imageUse']).toBe(true);
  });
});

test.describe('the signature screen', () => {
  test.skip(({ lowEnd }) => lowEnd, 'the page is the same');

  test('standing up it suggests turning the phone; turned, the drawing is kept, scaled, and nothing scrolls', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await page.setViewportSize({ width: 390, height: 844 });
    await openLink(page, mock, slug, 'consent');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await page.getByTestId('cl11-signature-row').click();
    await expect(page.getByTestId('cl11-signature-turn')).toBeVisible();
    await drawSignature(page);
    const pad = page.getByTestId('cl11-signature-pad');
    const tall = await pad.boundingBox();
    expect((tall?.width ?? 0) / (tall?.height ?? 1)).toBeCloseTo(3, 0);
    const inkTall = await pad.locator('path.sig-ink').getAttribute('d');
    await expectNoScroll(page);

    await page.setViewportSize({ width: 844, height: 390 });
    await expect(page.getByTestId('cl11-signature-turn')).toBeHidden();
    await expect(pad).toHaveAttribute('data-signed', 'true');
    const wide = await pad.boundingBox();
    expect((wide?.width ?? 0) / (wide?.height ?? 1)).toBeCloseTo(3, 0);
    expect(wide?.width ?? 0).toBeGreaterThan(tall?.width ?? 0);
    // The strokes live in the pad's own units: the same path, drawn larger.
    expect(await pad.locator('path.sig-ink').getAttribute('d')).toBe(inkTall);
    await expectNoScroll(page);
    for (const id of ['cl11-signature-done', 'cl11-signature-clear', 'cl11-signature-cancel']) {
      const button = await page.getByTestId(id).boundingBox();
      expect(button?.height ?? 0).toBeGreaterThanOrEqual(44);
      expect((button?.y ?? 0) + (button?.height ?? 0)).toBeLessThanOrEqual(390);
    }
    await page.getByTestId('cl11-signature-done').click();
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    expect(pngSize((await signature(mock, slug))['signaturePng'])).toEqual([900, 300]);
  });

  test('the signature step of her own form opens the same screen, and the drawing travels in the sealed answer (W5)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await openLink(page, mock, slug, 'signed');
    await page.getByTestId('cl10-continue').click();
    await expect(page.getByTestId('cl10-signature-text')).toContainText('I declare that the information above is true.');
    // One part: "Send" is on this step, dimmed until it is signed.
    const send = page.getByTestId('cl10-send');
    await expect(send).toHaveAttribute('aria-disabled', 'true');
    await expect(page.getByTestId('cl10-missing')).toBeVisible();
    await page.getByTestId('cl10-signer-name').fill('Ana Souza');
    await page.getByTestId('cl10-signature-row').click();
    await expect(page.getByTestId('cl11-signature-screen')).toBeVisible();
    await drawSignature(page);
    await page.getByTestId('cl11-signature-done').click();
    await expect(page.getByTestId('cl10-signature-redo')).toBeVisible();
    await expect(send).not.toHaveAttribute('aria-disabled', 'true');
    await send.click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    const answer = ofKind(await mock.inbox(slug), 'form')[0];
    const signed = (answer?.payload['answers'] as { value: { signature?: { name: string; png: string } } }[]).find((item) => item.value.signature !== undefined);
    expect(signed?.value.signature?.name).toBe('Ana Souza');
    expect(signed?.value.signature?.png.length ?? 0).toBeGreaterThan(100);
  });
});

/** Browser by browser (W7e): the steps that allow the camera where she is, never assuming an iPhone or Safari. */
const BROWSERS = [
  { name: 'Safari on an iPhone', browser: 'iosSafari', userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 Mobile/15E148 Safari/604.1', steps: ['cl11.camera.iosSafari.1', 'cl11.camera.iosSafari.2'] },
  { name: 'Chrome on an iPhone', browser: 'iosApp', userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/131.0.6778.73 Mobile/15E148 Safari/604.1', steps: ['cl11.camera.iosApp.1'], app: 'Chrome' },
  { name: 'Chrome on Android', browser: 'android', userAgent: 'Mozilla/5.0 (Linux; Android 14; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36', steps: ['cl11.camera.android.1', 'cl11.camera.android.2'] },
  { name: 'Samsung Internet', browser: 'android', userAgent: 'Mozilla/5.0 (Linux; Android 14; SM-S921B) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/26.0 Chrome/122.0.0.0 Mobile Safari/537.36', steps: ['cl11.camera.android.1', 'cl11.camera.android.2'] },
  { name: 'an app on an iPhone that names no browser', browser: 'unknown', userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148', steps: [] },
] as const;

for (const each of BROWSERS) {
  test.describe(`a blocked camera in ${each.name}`, () => {
    test.use({ userAgent: each.userAgent });
    test.skip(({ browserName, lowEnd }) => browserName !== 'chromium' || lowEnd, 'the browser is told by its user agent; one engine is enough');

    test('shows the steps for that browser', async ({ page, mock, slugFor }) => {
      await fakeCamera(page, 'denied');
      await openLink(page, mock, slugFor('maria'), 'consent', { selfie: true });
      await page.getByTestId('cl11-signer-name').fill('Marina Costa');
      await tap(page, 'cl11-agree');
      await signOnScreen(page, 'typed');
      await page.getByTestId('cl11-selfie-start').click();
      const help = page.getByTestId('cl11-camera-help');
      await expect(help).toHaveAttribute('data-browser', each.browser);
      for (const key of each.steps) await expect(page.getByTestId('cl11-camera-steps')).toContainText(words(key));
      if ('app' in each) await expect(page.getByTestId('cl11-camera-steps')).toContainText(words('cl11.camera.iosApp.2', { app: each.app }));
      if (each.browser === 'unknown') await expect(page.getByTestId('cl11-camera-generic')).toHaveText(words('cl11.camera.generic'));
      await expect(page.getByTestId('cl11-camera-retry')).toBeVisible();
      await expect(page.getByTestId('cl11-camera-app')).toBeVisible();
    });
  });
}

test.describe('Arabic, right to left', () => {
  test.use({ locale: 'ar' });

  test('the photo and file steps and the consent page mirror and never scroll sideways', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await openLink(page, mock, slug, 'requests');
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    await addPhotos(page, 2);
    await noHorizontalScroll(page);
    await page.getByTestId('cl10-continue').click();
    await page.getByTestId('req-file-input').setInputFiles({ name: 'blood-test.pdf', mimeType: 'application/pdf', buffer: PDF });
    // Her file's Latin name is isolated inside the right-to-left row.
    await expect(page.getByTestId('req-file-row-0').locator('bdi')).toHaveText('blood-test.pdf');
    await noHorizontalScroll(page);
    await page.getByTestId('cl10-continue').click();
    await tap(page, 'req-auth-box');
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    await noHorizontalScroll(page);

    await openLink(page, mock, slug, 'consent');
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await page.getByTestId('cl11-signature-row').click();
    await drawSignature(page);
    await noHorizontalScroll(page);
    await page.getByTestId('cl11-signature-done').click();
    await noHorizontalScroll(page);
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    expect(await signature(mock, slug)).toMatchObject({ signedName: 'Ana Souza', localeId: 'ar' });
  });
});
