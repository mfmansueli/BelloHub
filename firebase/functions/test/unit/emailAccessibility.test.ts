// The HTML part of every e-mail beyond AA (accessibility-excellence.md §2.8 and §4 "E-mail"): every template in all
// fourteen localizations, with and without the personal-link button and the place box, rendered the way the server
// sends it and checked by axe-core (jsdom) plus the rules axe cannot see: the wrapper roles named by the subject, the
// language and direction, the colour-scheme declaration, the hidden preheader, no address as link text, 14 px minimum.
import { JSDOM } from 'jsdom';
import axe from 'axe-core';
import { describe, expect, it } from 'vitest';

import { LOCALES, type LocaleId } from '../../src/contracts/common.js';
import { DisabledWhatsAppProvider } from '../../src/messaging/DisabledWhatsAppProvider.js';
import { EMAIL_MIN_FONT_PX } from '../../src/messaging/emailHtml.js';
import { EMAIL_TEMPLATE_IDS, type EmailTemplateId } from '../../src/messaging/emailTemplates.js';
import { ProviderClientMessenger } from '../../src/messaging/ProviderClientMessenger.js';
import { formatWhen } from '../../src/messaging/render.js';
import { FakeEmailProvider } from '../support/fakes.js';

const LINK = 'https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv';
const PAGE = 'https://bellohub.app/maria';
const PLACE = {
  lines: ['Rua Augusta 1200', 'São Paulo 01304-001'],
  directions: '2nd floor',
  maps: { apple: 'https://maps.apple.com/?address=Rua%20Augusta%201200', google: 'https://www.google.com/maps/search/?api=1&query=Rua%20Augusta%201200' }
};

interface Rendered {
  readonly subject: string;
  readonly html: string;
}

async function render(template: EmailTemplateId, locale: LocaleId, personal: boolean): Promise<Rendered> {
  const provider = new FakeEmailProvider();
  const messenger = new ProviderClientMessenger(provider, new DisabledWhatsAppProvider(), true);
  const link = personal ? LINK : PAGE;
  await messenger.sendEmail({
    template,
    to: 'ana@example.com',
    locale,
    vars: { code: '123456', professional: 'Maria', service: 'Facial', when: formatWhen(Date.UTC(2026, 11, 5, 13), 'America/Sao_Paulo', locale), link },
    ...(personal ? { place: PLACE, manageLink: link } : {})
  });
  const sent = provider.sent[0];
  if (sent?.html === undefined) throw new Error(`no HTML part for ${template} in ${locale}`);
  return { subject: sent.subject, html: sent.html };
}

// An e-mail is one article inside the mail app's own page: the page-level landmark and heading rules are the app's,
// not the message's.
const PAGE_LEVEL_RULES = { region: { enabled: false }, 'landmark-one-main': { enabled: false }, 'page-has-heading-one': { enabled: false } };

async function violations(html: string): Promise<string[]> {
  const dom = new JSDOM(html, { runScripts: 'outside-only', pretendToBeVisual: true });
  dom.window.eval(axe.source);
  const runner = (dom.window as unknown as { axe: typeof axe }).axe;
  const results = await runner.run(dom.window.document, {
    runOnly: { type: 'tag', values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice'] },
    rules: PAGE_LEVEL_RULES
  });
  dom.window.close();
  return results.violations.map((violation) => `${violation.id}: ${violation.help} (${violation.nodes.map((node) => node.target.join(' ')).join(', ')})`);
}

function structureProblems({ subject, html }: Rendered, locale: LocaleId): string[] {
  const { document } = new JSDOM(html).window;
  const problems: string[] = [];
  const root = document.documentElement;
  if (root.lang !== locale) problems.push(`html lang ${root.lang}`);
  if ((root.getAttribute('dir') === 'rtl') !== (locale === 'ar')) problems.push(`html dir ${root.getAttribute('dir') ?? 'none'}`);
  const article = document.querySelector('[role="article"]');
  if (article === null) problems.push('no role="article" wrapper');
  else {
    if (article.getAttribute('aria-roledescription') !== 'email') problems.push('wrapper roledescription');
    if (article.getAttribute('aria-label') !== subject) problems.push('wrapper is not named by the subject');
    if (article.getAttribute('lang') !== locale) problems.push('wrapper lang');
  }
  if (document.querySelector('meta[name="color-scheme"]')?.getAttribute('content') !== 'light dark') problems.push('no color-scheme meta');
  if (!(document.querySelector('style')?.textContent ?? '').includes('prefers-color-scheme: dark')) problems.push('no dark block');
  const preheader = document.body.firstElementChild;
  if (preheader?.getAttribute('aria-hidden') !== 'true' || !(preheader.getAttribute('style') ?? '').includes('display:none') || preheader.textContent.trim() === '') {
    problems.push('no hidden preheader first in the body');
  }
  for (const anchor of document.querySelectorAll('a')) {
    const text = anchor.textContent.trim();
    if (text === '' || /https?:\/\/|www\./.test(text)) problems.push(`link text "${text}"`);
    if (!(anchor.getAttribute('href') ?? '').startsWith('https://')) problems.push(`link target ${anchor.getAttribute('href') ?? ''}`);
  }
  for (const element of document.querySelectorAll('[style*="font-size"]')) {
    const size = Number(/font-size:(\d+)px/.exec(element.getAttribute('style') ?? '')?.[1] ?? 0);
    if (size < EMAIL_MIN_FONT_PX) problems.push(`${element.tagName} at ${size}px`);
  }
  return problems;
}

describe('e-mail HTML beyond AA', () => {
  it.each(LOCALES)('%s: every template passes axe and the structure rules, with and without the personal link', async (locale) => {
    const found: string[] = [];
    for (const template of EMAIL_TEMPLATE_IDS) {
      for (const personal of [true, false]) {
        const rendered = await render(template, locale, personal);
        const label = `${template}${personal ? ' (personal link)' : ''}`;
        for (const problem of [...structureProblems(rendered, locale), ...(await violations(rendered.html))]) found.push(`${label}: ${problem}`);
      }
    }
    expect(found).toEqual([]);
  });

  it('the checks do run: a message without a language or wrapper, with a bare address and an empty link, fails them', async () => {
    const broken = { subject: 'Visit', html: '<!doctype html><html><head><title>Visit</title></head><body><p style="font-size:12px">Hi <a href="https://x.test/m/t">https://x.test/m/t</a> <a href="https://x.test"></a></p></body></html>' };
    expect(structureProblems(broken, 'en').length).toBeGreaterThanOrEqual(6);
    expect((await violations(broken.html)).some((problem) => problem.startsWith('link-name'))).toBe(true);
  });

  it('shows the personal link as its button and the page link as "Choose a time", never the address', async () => {
    const personal = await render('bookingConfirmed', 'en', true);
    expect(personal.html).toContain(`href="${LINK}"`);
    expect(personal.html).toContain('>Change or cancel</a>');
    const page = await render('bookingDeclined', 'en', false);
    expect(page.html).toContain(`href="${PAGE}"`);
    expect(page.html).toContain('>Choose a time</a>');
  });

  it('previews the first paragraph without the address', async () => {
    const { html } = await render('bookingDeclined', 'en', false);
    const { document } = new JSDOM(html).window;
    const preview = (document.body.firstElementChild?.textContent ?? '').replace(/[\s\u034f\u200c]+/g, ' ').trim();
    expect(preview.startsWith('Maria could not confirm your request for Facial on')).toBe(true);
    expect(preview).not.toContain('https://');
  });

  it('ends the preview with a full stop where the text led into its link with a colon (w5-copy3)', async () => {
    const previewOf = async (locale: LocaleId): Promise<string> => {
      const { html } = await render('bookingDeclined', locale, false);
      const { document } = new JSDOM(html).window;
      return (document.body.firstElementChild?.textContent ?? '').replace(/[\s\u034f\u200c]+/g, ' ').trim();
    };
    expect(await previewOf('en')).toMatch(/choose another time here\.$/);
    expect(await previewOf('fr')).not.toMatch(/:$/);
    expect(await previewOf('hi')).toMatch(/।$/);
  });
});
