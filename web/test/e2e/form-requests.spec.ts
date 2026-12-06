// F3 phase A: the client's side of photo and file requests and of a consent by link (forms plan C, D and G; canvas
// 12.3 and 13; D191), on the test-only page `/__f3/...` until F1's shapes wire them into the form link. What is
// proved here: photos leave smaller and without metadata, one by one; one failed item is tried again on its own and
// the others are never sent twice; a slow network still gets everything through; the authorization box stops the
// send; the consent page asks for what it must, for a client and for a guardian, with a finger signature (or the typed
// name), and takes the selfie from the front camera only; Arabic reads right to left with no overflow.

import AxeBuilder from '@axe-core/playwright';
import type { Page, Request, Route } from '@playwright/test';

import { expect, noHorizontalScroll, open, tap, test } from './support';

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

interface Upload {
  readonly id: string;
  readonly base64: string;
}

/**
 * Answers the page's sends. `fail(id, attempt)` says whether this try of that item is cut; `delayMs` slows every
 * answer. Records every try, and the most sends in flight at once.
 */
async function serveUploads(page: Page, options: { fail?: (id: string, attempt: number) => boolean; delayMs?: number } = {}): Promise<{ tries: string[]; received: Map<string, Upload>; most: () => number }> {
  const tries: string[] = [];
  const received = new Map<string, Upload>();
  const attempts = new Map<string, number>();
  let inFlight = 0;
  let most = 0;
  await page.route('**/__test/f3-upload/**', async (route: Route, request: Request) => {
    const body = JSON.parse(request.postData() ?? '{}') as Upload;
    tries.push(body.id);
    const attempt = (attempts.get(body.id) ?? 0) + 1;
    attempts.set(body.id, attempt);
    inFlight += 1;
    most = Math.max(most, inFlight);
    if (options.delayMs !== undefined) await new Promise((resolve) => setTimeout(resolve, options.delayMs));
    inFlight -= 1;
    if (options.fail?.(body.id, attempt) === true) {
      await route.abort('internetdisconnected');
      return;
    }
    received.set(body.id, body);
    await route.fulfill({ status: 200, contentType: 'application/json', body: '{}' });
  });
  return { tries, received, most: () => most };
}

async function addPhotos(page: Page, count: number): Promise<void> {
  const files = [];
  for (let index = 0; index < count; index += 1) files.push({ name: `IMG_00${String(index)}.jpg`, mimeType: 'image/jpeg', buffer: await cameraPhoto(page, 3000, 2000) });
  await page.getByTestId('req-photo-input').setInputFiles(files);
  await expect(page.locator('.req-thumb img')).toHaveCount(count);
}

test.describe('photo and file requests', () => {
  test('photos leave smaller, upright and without metadata, one envelope each, after the authorization @core', async ({ page, guard }) => {
    const server = await serveUploads(page);
    await open(page, '/__f3/requests?visit=1');
    await expect(page.getByTestId('cl10-visit')).toContainText('December 10');
    await expect(page.getByTestId('cl10-visit')).toContainText('14:00');
    await expect(page.getByTestId('req-photo-tip')).toBeVisible();
    // Nothing to authorize yet: the box shows once something is about to be sent.
    await expect(page.getByTestId('req-auth')).toHaveCount(0);

    await addPhotos(page, 1);
    await expect(page.getByTestId('req-photo-count')).toHaveText('Photos: 1 of 3');
    await page.getByTestId('harness-send').click();
    await expect(page.getByTestId('req-photo-error')).toHaveText('Add 2 more photos to continue.');

    await addPhotos(page, 3);
    await expect(page.getByTestId('req-photo-count')).toHaveText('Photos: 3 of 3');
    // Three asked for: the tile to add more is gone.
    await expect(page.getByTestId('req-photo-add')).toHaveCount(0);

    // Unticked at the start; without it, nothing leaves.
    await expect(page.getByTestId('req-auth')).toContainText('Bello Hub does not open, see or keep');
    await expect(page.getByTestId('req-auth-box')).not.toBeChecked();
    await page.getByTestId('harness-send').click();
    await expect(page.getByTestId('req-auth')).toContainText('Tick the box to send your photos and files.');
    expect(server.tries).toHaveLength(0);

    await tap(page, 'req-auth-box');
    await page.getByTestId('harness-send').click();
    await expect(page.getByTestId('harness-done')).toBeVisible();
    expect(server.tries).toHaveLength(3);
    expect(new Set(server.tries).size).toBe(3);
    for (const upload of server.received.values()) {
      const photo = Buffer.from(upload.base64, 'base64');
      expect(Math.max(...Object.values(jpegSize(photo)))).toBe(2048);
      expect(metadataSegments(photo)).toEqual([]);
      expect(photo.includes(SECRET_PLACE)).toBe(false);
    }
    for (const request of guard.requests) expect(request.body ?? '').not.toContain(SECRET_PLACE);
    // The way back to her chat (D179), with no words of the form in it.
    await expect(page.getByTestId('cl10-back-to-chat')).toHaveAttribute('href', 'https://wa.me/5511987654321?text=');
  });

  test('one failed photo is tried again on its own; what went is never sent twice @core', async ({ page }) => {
    // The second item in the queue is cut until the connection comes back.
    let cut = true;
    const order: string[] = [];
    const tries: string[] = [];
    await page.route('**/__test/f3-upload/**', async (route, request) => {
      const { id } = JSON.parse(request.postData() ?? '{}') as Upload;
      tries.push(id);
      if (!order.includes(id)) order.push(id);
      if (cut && order.indexOf(id) === 1) {
        await route.abort('internetdisconnected');
        return;
      }
      await route.fulfill({ status: 200, contentType: 'application/json', body: '{}' });
    });
    await open(page, '/__f3/requests?wait=10');
    await addPhotos(page, 3);
    await tap(page, 'req-auth-box');
    await page.getByTestId('harness-send').click();

    const rows = page.locator('[data-testid^="req-upload-"][data-status]');
    await expect(rows).toHaveCount(3);
    await expect(rows.nth(1)).toHaveAttribute('data-status', 'failed');
    await expect(rows.nth(0)).toHaveAttribute('data-status', 'sent');
    await expect(rows.nth(2)).toHaveAttribute('data-status', 'sent');
    await expect(rows.nth(1)).toContainText('Not sent');
    await expect(page.getByTestId('req-upload-progress')).toHaveText('Sent: 2 of 3');
    // The failing one was tried by itself a few times before it waited for her; the others once each.
    const failing = order[1] ?? '';
    expect(tries.filter((id) => id === failing)).toHaveLength(3);
    expect(tries.filter((id) => id !== failing)).toHaveLength(2);

    cut = false;
    await page.getByTestId(`req-retry-${failing}`).click();
    await expect(page.getByTestId('harness-done')).toBeVisible();
    // Only the failed one went again.
    expect(tries.filter((id) => id === failing)).toHaveLength(4);
    expect(tries.filter((id) => id !== failing)).toHaveLength(2);
  });

  test('a slow network gets every item through, one at a time, saying what it is doing', async ({ page }) => {
    const server = await serveUploads(page, { delayMs: 1200 });
    await open(page, '/__f3/requests?count=2');
    await addPhotos(page, 2);
    await tap(page, 'req-auth-box');
    await page.getByTestId('harness-send').click();
    await expect(page.locator('[data-status="sending"]')).toHaveCount(1);
    await expect(page.locator('[data-status="sending"]')).toContainText('Sending…');
    await expect(page.getByTestId('harness-done')).toBeVisible({ timeout: 20_000 });
    expect(server.most()).toBe(1);
    expect(server.tries).toHaveLength(2);
  });

  test('files: a PDF as it is, a picture re-encoded, other types and files over 10 MB refused, each removable', async ({ page }) => {
    const server = await serveUploads(page);
    await open(page, '/__f3/requests?required=0');
    const input = page.getByTestId('req-file-input');
    await input.setInputFiles({ name: 'notes.docx', mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', buffer: Buffer.from('PK') });
    await expect(page.getByTestId('req-file-notice')).toHaveText('notes.docx cannot be sent. Choose a PDF or a photo.');
    await input.setInputFiles({ name: 'big.pdf', mimeType: 'application/pdf', buffer: Buffer.alloc(10 * 1024 * 1024 + 1) });
    await expect(page.getByTestId('req-file-notice')).toHaveText('big.pdf is larger than 10 MB.');

    await input.setInputFiles([
      { name: 'blood-test.pdf', mimeType: 'application/pdf', buffer: PDF },
      { name: 'report.jpg', mimeType: 'image/jpeg', buffer: await cameraPhoto(page, 1200, 1600) },
    ]);
    await expect(page.getByTestId('req-file-row-0')).toContainText('blood-test.pdf');
    await expect(page.getByTestId('req-file-row-1')).toContainText('report.jpg');
    // Two allowed: no more "Add a file".
    await expect(page.getByTestId('req-file-add')).toHaveCount(0);
    await page.getByTestId('req-file-remove-1').click();
    await expect(page.getByTestId('req-file-row-1')).toHaveCount(0);
    await expect(page.getByTestId('req-file-add')).toBeFocused();
    await page.getByTestId('req-file-input').setInputFiles({ name: 'report.jpg', mimeType: 'image/jpeg', buffer: await cameraPhoto(page, 1200, 1600) });

    await tap(page, 'req-auth-box');
    await page.getByTestId('harness-send').click();
    await expect(page.getByTestId('harness-done')).toBeVisible();
    const bodies = [...server.received.values()].map((upload) => Buffer.from(upload.base64, 'base64'));
    expect(bodies.some((bytes) => bytes.equals(PDF))).toBe(true);
    const picture = bodies.find((bytes) => bytes[0] === 0xff && bytes[1] === 0xd8);
    if (picture === undefined) throw new Error('no picture sent');
    expect(metadataSegments(picture)).toEqual([]);
    expect(picture.includes(SECRET_PLACE)).toBe(false);
  });

  test('removing a photo gives the tile back, focused, and the page passes axe', async ({ page }) => {
    await open(page, '/__f3/requests?count=2');
    await addPhotos(page, 2);
    await page.getByTestId('req-photo-remove-0').click();
    await expect(page.locator('.req-thumb img')).toHaveCount(1);
    await expect(page.getByTestId('req-photo-add')).toBeFocused();
    await expect(page.getByTestId('req-photo-remove-0')).toHaveAttribute('aria-label', 'Remove photo 1');
    // Colors are measured on the settled page, as in a11y.spec: no entrance fade half-way.
    await page.emulateMedia({ reducedMotion: 'reduce' });
    await page.evaluate(() => Promise.all(document.getAnimations().map((animation) => animation.finished.catch(() => undefined))));
    const results = await new AxeBuilder({ page }).include('main').analyze();
    expect(results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`)).toEqual([]);
  });

  test('without a WhatsApp number there is no way back to a chat', async ({ page }) => {
    await serveUploads(page);
    await open(page, '/__f3/requests?count=1&wa=0');
    await addPhotos(page, 1);
    await tap(page, 'req-auth-box');
    await page.getByTestId('harness-send').click();
    await expect(page.getByTestId('harness-done')).toBeVisible();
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

function signedOf(text: string | null): Record<string, unknown> {
  return JSON.parse(text ?? '{}') as Record<string, unknown>;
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

test.describe('the consent page', () => {
  test('asks for the name, the agreement and the signature, then hands over what was signed @core', async ({ page }) => {
    await open(page, '/__f3/consent?original=1&visit=1');
    await expect(page.getByTestId('cl11-text')).toContainText('microneedling can leave the skin red');
    await expect(page.getByTestId('cl10-visit')).toContainText('December 10');
    await expect(page.getByTestId('cl11-agree')).not.toBeChecked();
    // No selfie asked: one step, and "Sign" is on it.
    await expect(page.getByTestId('cl11-step')).toHaveCount(0);

    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('cl11-signer-name')).toBeFocused();
    await expect(page.locator('main')).toContainText('Write your full name.');
    await expect(page.locator('main')).toContainText('Tick the box to sign.');
    await expect(page.locator('main')).toContainText('Sign in the box with your finger.');

    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    // A tap is not a signature.
    await page.getByTestId('cl11-signature-pad').scrollIntoViewIfNeeded();
    const box = await page.getByTestId('cl11-signature-pad').boundingBox();
    await page.mouse.click((box?.x ?? 0) + 20, (box?.y ?? 0) + 20);
    await page.getByTestId('cl11-sign').click();
    await expect(page.locator('main')).toContainText('Sign in the box with your finger.');
    await page.getByTestId('cl11-signature-clear').click();
    await drawSignature(page);
    await expect(page.getByTestId('cl11-signature-pad')).toHaveAttribute('data-signed', 'true');
    await page.getByTestId('cl11-sign').click();

    const signed = signedOf(await page.getByTestId('harness-signed').textContent());
    expect(signed).toMatchObject({ version: 2, textHash: '3f9a21c7', signedName: 'Ana Souza', minor: null, selfieJpeg: null, localeId: 'en' });
    expect(signed['signature']).toMatchObject({ method: 'drawn' });
    // The picture sealed with it: a 900 by 300 PNG.
    const png = Buffer.from((await page.getByTestId('harness-png').textContent()) ?? '', 'base64');
    expect(png.subarray(1, 4).toString('latin1')).toBe('PNG');
    expect([png.readUInt32BE(16), png.readUInt32BE(20)]).toEqual([900, 300]);
  });

  test('a guardian signs for someone under 18: their name, and who the guardian is (canvas 12.3)', async ({ page }) => {
    await open(page, '/__f3/consent');
    await tap(page, 'cl11-who-minor');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await expect(page.getByTestId('cl11-agree').locator('xpath=..')).toContainText('as their parent or guardian');
    await drawSignature(page);
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('cl11-minor-name')).toBeFocused();
    await expect(page.locator('main')).toContainText('Choose who you are.');
    await page.getByTestId('cl11-minor-name').fill('Laura Souza');
    await tap(page, 'cl11-relation-mother');
    await page.getByTestId('cl11-sign').click();
    const signed = signedOf(await page.getByTestId('harness-signed').textContent());
    expect(signed).toMatchObject({ signedName: 'Ana Souza', minor: { name: 'Laura Souza', relation: 'mother' } });
  });

  test('anyone who cannot draw signs with the typed name, which stays required', async ({ page }) => {
    await open(page, '/__f3/consent');
    await page.getByTestId('cl11-signature-mode').click();
    await expect(page.getByTestId('cl11-signature-typed')).toContainText('Your name goes here');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await expect(page.getByTestId('cl11-signature-typed')).toContainText('Ana Souza');
    await tap(page, 'cl11-agree');
    await page.emulateMedia({ reducedMotion: 'reduce' });
    await page.evaluate(() => Promise.all(document.getAnimations().map((animation) => animation.finished.catch(() => undefined))));
    const results = await new AxeBuilder({ page }).include('main').analyze();
    expect(results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`)).toEqual([]);
    await page.getByTestId('cl11-sign').click();
    const signed = signedOf(await page.getByTestId('harness-signed').textContent());
    expect(signed['signature']).toMatchObject({ method: 'typed' });
    // Her typed name is drawn as the signature's picture: the copy always has one.
    const png = Buffer.from((await page.getByTestId('harness-png').textContent()) ?? '', 'base64');
    expect([png.readUInt32BE(16), png.readUInt32BE(20)]).toEqual([900, 300]);
  });

  test('the selfie: a second step, the front camera only, no gallery, the camera off once taken (D191)', async ({ page }) => {
    await fakeCamera(page, 'front');
    await open(page, '/__f3/consent?selfie=1');
    await expect(page.getByTestId('cl11-step')).toHaveText('Step 1 of 2');
    await page.getByTestId('cl11-signer-name').fill('Marina Costa');
    await tap(page, 'cl11-agree');
    await drawSignature(page);
    await page.getByTestId('cl11-continue').click();
    await expect(page.getByTestId('cl11-step')).toHaveText('Step 2 of 2');
    await expect(page.getByTestId('cl11-selfie')).toContainText('So Maria knows it was you who signed.');
    // No way to pick a picture: there is no file input on this step.
    await expect(page.locator('input[type="file"]')).toHaveCount(0);
    await page.getByTestId('cl11-sign').click();
    await expect(page.getByTestId('cl11-selfie-error')).toHaveText('Take the selfie to sign.');

    await page.getByTestId('cl11-selfie-start').click();
    await expect(page.getByTestId('cl11-selfie-video')).toBeVisible();
    const asks = await page.evaluate(() => (window as unknown as { __cameraAsks: MediaStreamConstraints[] }).__cameraAsks);
    expect(asks).toEqual([{ audio: false, video: { facingMode: 'user', width: { ideal: 1280 }, height: { ideal: 1280 } } }]);
    // "Take" waits for the camera's first frame.
    await expect(page.getByTestId('cl11-selfie-take')).not.toHaveAttribute('aria-busy', 'true');
    await page.getByTestId('cl11-selfie-take').click();
    await expect(page.getByTestId('cl11-selfie-image')).toBeVisible();
    await expect(page.getByTestId('cl11-selfie-video')).toHaveCount(0);
    await page.getByTestId('cl11-sign').click();

    const selfie = Buffer.from((await page.getByTestId('harness-selfie').textContent()) ?? '', 'base64');
    expect(jpegSize(selfie)).toEqual({ width: 480, height: 480 });
    expect(metadataSegments(selfie)).toEqual([]);
  });

  test('a blocked camera says how to allow it', async ({ page }) => {
    await fakeCamera(page, 'denied');
    await open(page, '/__f3/consent?selfie=1');
    await page.getByTestId('cl11-signer-name').fill('Marina Costa');
    await tap(page, 'cl11-agree');
    await drawSignature(page);
    await page.getByTestId('cl11-continue').click();
    await page.getByTestId('cl11-selfie-start').click();
    await expect(page.getByTestId('cl11-selfie-problem')).toHaveAttribute('data-problem', 'denied');
    await expect(page.getByTestId('cl11-selfie-start')).toHaveText('Try again');
  });

  test.describe('on a computer', () => {
    test.use({ hasTouch: false, isMobile: false, viewport: { width: 1280, height: 800 } });

    test('offers a code to open the page on a phone, and this computer\'s camera too', async ({ page }) => {
      await fakeCamera(page, 'front');
      await open(page, '/__f3/consent?selfie=1');
      await page.getByTestId('cl11-signer-name').fill('Marina Costa');
      await tap(page, 'cl11-agree');
      await drawSignature(page);
      await page.getByTestId('cl11-continue').click();
      await expect(page.getByTestId('cl11-phone')).toBeVisible();
      await expect(page.getByTestId('cl11-qr')).toHaveAttribute('aria-label', 'QR code that opens this page on a phone');
      await expect(page.getByTestId('cl11-phone')).toContainText('/__f3/consent?selfie=1');
      await expect(page.getByTestId('cl11-selfie-start')).toHaveText("Use this computer's camera");
    });
  });
});

test.describe('Arabic, right to left', () => {
  test.use({ locale: 'ar' });

  test('the photo and file steps and the consent page mirror and never scroll sideways', async ({ page }) => {
    await serveUploads(page);
    await open(page, '/__f3/requests?count=2');
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    await addPhotos(page, 2);
    await page.getByTestId('req-file-input').setInputFiles({ name: 'blood-test.pdf', mimeType: 'application/pdf', buffer: PDF });
    await noHorizontalScroll(page);
    // Her file's Latin name is isolated inside the right-to-left row.
    await expect(page.getByTestId('req-file-row-0').locator('bdi')).toHaveText('blood-test.pdf');
    await tap(page, 'req-auth-box');
    await page.getByTestId('harness-send').click();
    await expect(page.getByTestId('harness-done')).toBeVisible();
    await noHorizontalScroll(page);

    await open(page, '/__f3/consent');
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    await page.getByTestId('cl11-signer-name').fill('Ana Souza');
    await tap(page, 'cl11-agree');
    await drawSignature(page);
    await noHorizontalScroll(page);
    await page.getByTestId('cl11-sign').click();
    expect(signedOf(await page.getByTestId('harness-signed').textContent())).toMatchObject({ signedName: 'Ana Souza', localeId: 'ar' });
  });
});
