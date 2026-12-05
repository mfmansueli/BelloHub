// D177: after she booked, the confirmation offers to send a photo of herself to the professional. It is optional, it
// comes only after the booking is done, it is sealed in the browser (kind `avatar`), it carries no metadata, and the
// page asks for it once: never again on that device, and never when the app's link says she already has one (`f=1`).

import AxeBuilder from '@axe-core/playwright';
import type { Page } from '@playwright/test';

import { bookEverything, bookUntilResult, chooseSlot, confirmFirstVisit, fillYou, verify } from './flows';
import { expect, open, test, type Guard } from './support';

// A camera writes its metadata (place, device) into the file. This marker stands in for it: it must never leave.
const SECRET_PLACE = 'GPS-SECRET-PLACE-7f3a91';
const MAX_SEALED = 193 * 1024;

/** A 600 by 900 JPEG drawn in the page, with a metadata segment (XMP) carrying SECRET_PLACE, as a phone photo has. */
async function portraitPhoto(page: Page): Promise<Buffer> {
  const base64 = await page.evaluate(() => {
    const canvas = document.createElement('canvas');
    canvas.width = 600;
    canvas.height = 900;
    const context = canvas.getContext('2d');
    if (context === null) throw new Error('no canvas');
    context.fillStyle = '#b0413e';
    context.fillRect(0, 0, 600, 900);
    context.fillStyle = '#3e8e5a';
    context.fillRect(0, 250, 600, 400);
    return canvas.toDataURL('image/jpeg', 0.9).split(',')[1] ?? '';
  });
  const jpeg = Buffer.from(base64, 'base64');
  const xmp = Buffer.from(`http://ns.adobe.com/xap/1.0/\0<x:xmpmeta>${SECRET_PLACE}</x:xmpmeta>`, 'latin1');
  const length = Buffer.alloc(2);
  length.writeUInt16BE(xmp.length + 2);
  return Buffer.concat([jpeg.subarray(0, 2), Buffer.from([0xff, 0xe1]), length, xmp, jpeg.subarray(2)]);
}

/** Width and height from a JPEG's frame header. */
function jpegSize(bytes: Buffer): { width: number; height: number } {
  let at = 2;
  while (at + 9 < bytes.length) {
    if (bytes[at] !== 0xff) throw new Error('not a JPEG segment');
    const marker = bytes[at + 1] ?? 0;
    if (marker >= 0xc0 && marker <= 0xc3) return { height: bytes.readUInt16BE(at + 5), width: bytes.readUInt16BE(at + 7) };
    at += 2 + bytes.readUInt16BE(at + 2);
  }
  throw new Error('no frame header');
}

/** The application segments of a JPEG (APP1 to APP15). APP0 is the plain JFIF header. */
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

async function choosePhoto(page: Page, file: { name: string; mimeType: string; buffer: Buffer }): Promise<void> {
  await page.getByTestId('photo-offer-input').setInputFiles(file);
}

function sealedSends(guard: Guard): { kind: string; ct: string }[] {
  return guard.requests
    .filter((request) => request.method === 'POST' && request.url.endsWith('/api/submitSealed'))
    .map((request) => (JSON.parse(request.body ?? '{}') as { data: { envelope: { kind: string; ct: string } } }).data.envelope);
}

async function storageKeys(page: Page): Promise<{ local: Record<string, string>; session: Record<string, string> }> {
  return page.evaluate(() => ({ local: Object.fromEntries(Object.entries(localStorage)), session: Object.fromEntries(Object.entries(sessionStorage)) }));
}

test.describe('the photo card on the confirmation', () => {
  test('takes a photo, shows it in a circle, sends it sealed without metadata, and never asks again on this device @core', async ({ page, mock, slugFor, guard }) => {
    const slug = slugFor('maria');
    await bookEverything(page, slug);

    const card = page.getByTestId('photo-offer');
    await expect(card).toBeVisible();
    await expect(card).toContainText('Want to send a photo of yourself?');
    await expect(card).toContainText('Only Maria can see it.');
    // Nothing was sent just by showing the card.
    expect(sealedSends(guard)).toHaveLength(0);

    await choosePhoto(page, { name: 'IMG_0412.jpg', mimeType: 'image/jpeg', buffer: await portraitPhoto(page) });

    await expect(page.getByTestId('photo-offer-preview')).toBeVisible();
    await expect(page.locator('#photo-offer-title')).toBeFocused();
    const preview = page.getByTestId('photo-offer-image');
    await expect(preview).toHaveAttribute('alt', 'Your photo, as Maria will see it');
    expect(await preview.evaluate((image: HTMLImageElement) => [image.naturalWidth, image.naturalHeight])).toEqual([400, 400]);

    await page.getByTestId('photo-offer-use').click();

    await expect(page.getByTestId('photo-offer-sent')).toContainText('Photo sent to Maria');
    const [item, ...others] = (await mock.inbox(slug)).filter((entry) => entry.kind === 'avatar');
    expect(others).toHaveLength(0);
    if (item === undefined) throw new Error('no photo in the mailbox');
    const bookings = await mock.bookings(slug);
    expect(item.bookingId).toBe(bookings[0]?.id);
    expect(item.sizeBytes).toBeLessThanOrEqual(MAX_SEALED);
    expect(Object.keys(item.payload).sort()).toEqual(['_pad', 'bookingId', 'photoJpeg', 'schema', 'submittedAt']);
    expect(item.payload['schema']).toBe(1);
    const photo = Buffer.from(String(item.payload['photoJpeg']), 'base64');
    expect(photo.length).toBeLessThanOrEqual(120_000);
    expect(jpegSize(photo)).toEqual({ width: 400, height: 400 });
    // No EXIF, XMP or any other application segment: not the camera's, not the one a browser's encoder adds.
    expect(metadataSegments(photo)).toEqual([]);
    expect(photo.includes(SECRET_PLACE)).toBe(false);

    // On the wire: one sealed envelope of kind avatar, nothing of the photo or its metadata in clear.
    const sends = sealedSends(guard);
    expect(sends.map((envelope) => envelope.kind)).toEqual(['avatar']);
    for (const request of guard.requests) expect(request.body ?? '').not.toContain(SECRET_PLACE);

    // The device remembers "sent" under a hash of the address, and nothing about her.
    const stored = await storageKeys(page);
    const photoKeys = Object.keys(stored.local).filter((key) => key.startsWith('bh.photo'));
    expect(photoKeys).toHaveLength(1);
    expect(photoKeys[0]).toMatch(/^bh\.photoSent\.[0-9a-f]{12}$/);
    expect(stored.local[photoKeys[0] ?? '']).toBe('1');
    expect(JSON.stringify(photoKeys)).not.toContain(slug);

    // A reload of the confirmation, and her next booking from this device, do not ask again.
    await page.reload();
    await expect(page.getByTestId('booking-card')).toBeVisible();
    await expect(page.getByTestId('photo-offer')).toHaveCount(0);
    await page.getByTestId('back-to-page').click();
    await bookEverything(page, slug, { email: 'helena.second@example.com', phone: '11 98765 4321', slotIndex: 1 });
    await expect(page.getByTestId('view-appointment')).toBeVisible();
    await expect(page.getByTestId('photo-offer')).toHaveCount(0);
  });

  test('"Not now" closes the card, sends nothing and gives the focus back to the screen', async ({ page, slugFor, guard }) => {
    await bookEverything(page, slugFor('maria'));
    await expect(page.getByTestId('photo-offer')).toBeVisible();

    await page.getByTestId('photo-offer-later').click();

    await expect(page.getByTestId('photo-offer')).toHaveCount(0);
    await expect(page.locator('#page-title')).toBeFocused();
    expect(sealedSends(guard)).toHaveLength(0);
    expect(Object.keys((await storageKeys(page)).local).filter((key) => key.startsWith('bh.photo'))).toEqual([]);
  });

  test('is not shown when the link from her app says the professional already has her photo (f=1)', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await open(page, `/${slug}?f=1`);
    await page.getByTestId('service-brazilian').click();
    await page.getByTestId('continue').click();
    await chooseSlot(page);
    await fillYou(page);
    await verify(page);
    await confirmFirstVisit(page);

    await expect(page.getByTestId('booking-card')).toBeVisible();
    await expect(page.getByTestId('view-appointment')).toBeVisible();
    await expect(page.getByTestId('photo-offer')).toHaveCount(0);
  });

  test('a request that waits for her answer can send a photo too (Bk-10)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-approval');
    await bookUntilResult(page, slug);
    await expect(page.getByTestId('request-sent')).toBeVisible();

    await choosePhoto(page, { name: 'me.jpg', mimeType: 'image/jpeg', buffer: await portraitPhoto(page) });
    await page.getByTestId('photo-offer-use').click();

    await expect(page.getByTestId('photo-offer-sent')).toBeVisible();
    expect((await mock.inbox(slug)).map((entry) => entry.kind)).toEqual(['avatar']);
  });

  test('says when a file is not a picture it can use, and lets her pick another', async ({ page, slugFor }) => {
    await bookEverything(page, slugFor('maria'));

    await choosePhoto(page, { name: 'notes.jpg', mimeType: 'image/jpeg', buffer: Buffer.from('not a picture at all') });

    await expect(page.getByTestId('photo-offer-error')).toHaveText('We could not use that photo. Try another one.');
    await expect(page.getByTestId('photo-offer')).toBeVisible();
    await choosePhoto(page, { name: 'me.jpg', mimeType: 'image/jpeg', buffer: await portraitPhoto(page) });
    await expect(page.getByTestId('photo-offer-preview')).toBeVisible();
    await expect(page.getByTestId('photo-offer-error')).toHaveCount(0);
  });

  test('offline, it says so and keeps the photo; the retry sends the same sealed bytes once', async ({ page, mock, slugFor, guard }) => {
    const slug = slugFor('maria');
    await bookEverything(page, slug);
    await choosePhoto(page, { name: 'me.jpg', mimeType: 'image/jpeg', buffer: await portraitPhoto(page) });
    await page.route('**/api/submitSealed', (route) => route.abort('internetdisconnected'));

    await page.getByTestId('photo-offer-use').click();

    await expect(page.getByTestId('photo-offer-error')).toContainText('No connection');
    await expect(page.getByTestId('photo-offer-image')).toBeVisible();
    expect(await mock.inbox(slug)).toHaveLength(0);

    await page.unroute('**/api/submitSealed');
    await page.getByTestId('photo-offer-use').click();

    await expect(page.getByTestId('photo-offer-sent')).toBeVisible();
    expect(await mock.inbox(slug)).toHaveLength(1);
    const sent = sealedSends(guard);
    expect(sent).toHaveLength(2);
    expect(sent[1]?.ct).toBe(sent[0]?.ct);
  });

  test('has 44 px targets and no accessibility problems, in the question and the preview', async ({ page, slugFor }, testInfo) => {
    await bookEverything(page, slugFor('maria'));
    const scan = async (): Promise<void> => {
      // Colors are measured on the settled screen: alone on a fast Mac, axe can catch the card while the screen is
      // still fading in (the button read as #efefee on #f4f4f3). The wait is bounded, so a looping effect cannot hang it.
      await page.evaluate(() => Promise.race([
        Promise.all(document.getAnimations()
          .filter((animation) => animation.playState === 'running' && animation.effect?.getTiming().iterations !== Infinity)
          .map((animation) => animation.finished.catch(() => undefined))),
        new Promise((resolve) => { setTimeout(resolve, 3000); }),
      ]));
      const results = await new AxeBuilder({ page }).include('.photo-offer').withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice']).analyze();
      expect(results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`)).toEqual([]);
    };
    for (const id of ['photo-offer-choose', 'photo-offer-later']) {
      const box = await page.getByTestId(id).boundingBox();
      expect(box?.height ?? 0).toBeGreaterThanOrEqual(44);
    }
    await scan();
    if (testInfo.project.name === 'chromium') await page.getByTestId('photo-offer').screenshot({ path: testInfo.outputPath('photo-offer-light.png'), animations: 'disabled' });

    await choosePhoto(page, { name: 'me.jpg', mimeType: 'image/jpeg', buffer: await portraitPhoto(page) });
    await expect(page.getByTestId('photo-offer-preview')).toBeVisible();
    for (const id of ['photo-offer-use', 'photo-offer-other']) {
      const box = await page.getByTestId(id).boundingBox();
      expect(box?.height ?? 0).toBeGreaterThanOrEqual(44);
    }
    await scan();
    if (testInfo.project.name === 'chromium') await page.getByTestId('photo-offer-preview').screenshot({ path: testInfo.outputPath('photo-preview-light.png'), animations: 'disabled' });
  });
});

test.describe('right to left, dark', () => {
  test.use({ locale: 'ar', colorScheme: 'dark' });

  test('the card reads right to left in Arabic, in the dark', async ({ page, slugFor }, testInfo) => {
    await bookEverything(page, slugFor('maria'));
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    const card = page.getByTestId('photo-offer');
    await expect(card).toContainText('إرسال صورتك؟');
    if (testInfo.project.name === 'chromium') await card.screenshot({ path: testInfo.outputPath('photo-offer-ar-dark.png'), animations: 'disabled' });

    await choosePhoto(page, { name: 'me.jpg', mimeType: 'image/jpeg', buffer: await portraitPhoto(page) });
    await page.getByTestId('photo-offer-use').click();
    const sent = page.getByTestId('photo-offer-sent');
    await expect(sent).toBeVisible();
    // The small circle sits at the start of the line: on the right in Arabic.
    const circle = await sent.locator('.photo-offer-mini').boundingBox();
    const words = await sent.locator('h2').boundingBox();
    expect((circle?.x ?? 0)).toBeGreaterThan(words?.x ?? 0);
    if (testInfo.project.name === 'chromium') await sent.screenshot({ path: testInfo.outputPath('photo-sent-ar-dark.png'), animations: 'disabled' });
  });
});

test.describe('reduced motion', () => {
  test.use({ reducedMotion: 'reduce' });

  test('the photo appears at once, without the fade', async ({ page, slugFor }) => {
    await bookEverything(page, slugFor('maria'));
    await choosePhoto(page, { name: 'me.jpg', mimeType: 'image/jpeg', buffer: await portraitPhoto(page) });
    const ring = page.locator('.photo-offer-ring');
    await expect(ring).toBeVisible();
    expect(await ring.evaluate((element) => getComputedStyle(element).animationName)).toBe('none');
  });
});
