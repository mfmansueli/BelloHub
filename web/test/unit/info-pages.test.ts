// Bello Hub's own pages (wave 5 AX-S, D96): the routes the App Store links (privacy, terms, support) and the
// accessibility statement (D95), the old /legal/* addresses, and the texts the build embeds for them.

import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

import { isValidSlug, parseRoute, routePath, type Route } from '../../src/app/router';
import { LOCALE_IDS } from '../../src/lib/locales';
import { hasLegal, SUPPORT_EMAIL } from '../../src/legal';
import { supportMailto } from '../../src/routes/info/HelpPage';
import { loadLicenses } from '../../src/lib/phone/licenses';
import { offersInfoPage } from '../../src/routes/info/InfoLinks';

const here = dirname(fileURLToPath(import.meta.url));
const generated = resolve(here, '../../src/legal/generated');
const operator = JSON.parse(readFileSync(resolve(here, '../../../Config/Legal/operator.json'), 'utf8')) as {
  name: string;
  email: string;
  address: string;
};

describe('the info pages', () => {
  it('each has a one-word address that round-trips', () => {
    for (const kind of ['privacy', 'terms', 'help', 'accessibility', 'impressum'] as const) {
      const route: Route = { kind };
      expect(parseRoute(`/${kind}`)).toEqual(route);
      expect(parseRoute(`/${kind}/`)).toEqual(route);
      expect(routePath(route)).toBe(`/${kind}`);
    }
  });

  it('keep the /legal/terms and /legal/privacy addresses of the first store drafts', () => {
    expect(parseRoute('/legal/terms')).toEqual({ kind: 'terms' });
    expect(parseRoute('/legal/privacy')).toEqual({ kind: 'privacy' });
    // The license texts (decision R) share the reserved word, so no professional's address is taken.
    expect(parseRoute('/legal/licenses')).toEqual({ kind: 'licenses' });
    expect(routePath({ kind: 'licenses' })).toBe('/legal/licenses');
    expect(parseRoute('/licenses')).toEqual({ kind: 'slug', slug: 'licenses', step: 'home' });
    expect(parseRoute('/legal')).toEqual({ kind: 'notFound' });
    expect(parseRoute('/legal/help')).toEqual({ kind: 'notFound' });
    expect(parseRoute('/legal/terms/x')).toEqual({ kind: 'notFound' });
    expect(parseRoute('/terms/x')).toEqual({ kind: 'notFound' });
  });

  it('are words no professional can take as an address', () => {
    for (const word of ['privacy', 'terms', 'help', 'accessibility', 'legal', 'impressum']) expect(isValidSlug(word)).toBe(false);
  });

  it('never read an inherited property as a page (a slug like "constructor" stays a professional page)', () => {
    expect(parseRoute('/constructor')).toEqual({ kind: 'slug', slug: 'constructor', step: 'home' });
    expect(parseRoute('/tostring')).toEqual({ kind: 'slug', slug: 'tostring', step: 'home' });
  });
});

describe('the help page', () => {
  it('writes to the operator address of Config/Legal/operator.json (D64, D79)', () => {
    expect(SUPPORT_EMAIL).toBe(operator.email);
  });

  it('opens an e-mail with a subject and nothing else filled in', () => {
    const link = supportMailto('support@example.com', 'Bello Hub: Help & support');
    expect(link).toBe('mailto:support@example.com?subject=Bello%20Hub%3A%20Help%20%26%20support');
    expect(link).not.toContain('body=');
  });
});

describe('the license texts', () => {
  const answer = (body: string, type: string): Response => new Response(body, { headers: { 'Content-Type': type } });

  it('are the text file of the site, and never the page the site answers for a missing file', async () => {
    expect(await loadLicenses(() => Promise.resolve(answer('MIT', 'text/plain; charset=utf-8')))).toBe('MIT');
    await expect(loadLicenses(() => Promise.resolve(answer('<!doctype html>', 'text/html; charset=utf-8')))).rejects.toThrow();
  });

  it('name both libraries', () => {
    const text = readFileSync(resolve(here, '../../public/phone/licenses.txt'), 'utf8');
    for (const word of ['libphonenumber-js', 'MIT', 'Apache License']) expect(text).toContain(word);
  });
});

describe('the texts the pages embed', () => {
  for (const document of ['terms-dpa', 'accessibility-statement'] as const) {
    it(`${document} exists in all fourteen localizations with its title and no unfilled operator field`, () => {
      for (const locale of LOCALE_IDS) {
        const text = readFileSync(resolve(generated, document, `${locale}.json`), 'utf8');
        const file = JSON.parse(text) as { version: string; blocks: { type: string }[] };
        expect(file.version, `${document}/${locale}`).toMatch(/^\d{4}-\d{2}/);
        expect(file.blocks[0]?.type, `${document}/${locale}`).toBe('h1');
        expect(text, `${document}/${locale}`).not.toContain('[OPERATOR_');
      }
    });
  }

  it('the Impressum exists in German only and names the operator, the full postal address and the e-mail (D105)', () => {
    const text = readFileSync(resolve(generated, 'impressum', 'de.json'), 'utf8');
    const file = JSON.parse(text) as { version: string; localization: string; blocks: { type: string }[] };
    expect(file.localization).toBe('de');
    expect(file.blocks[0]?.type).toBe('h1');
    for (const value of [operator.name, operator.address, operator.email]) expect(text).toContain(value);
    expect(text).not.toContain('[OPERATOR_');
    expect(text.toLowerCase()).not.toContain('representative');
    for (const locale of LOCALE_IDS.filter((id) => id !== 'de')) expect(hasLegal('impressum', locale), locale).toBe(false);
    expect(hasLegal('impressum', 'de')).toBe(true);
  });

  it('only German pages link the Impressum; every other info page is offered in every language', () => {
    for (const locale of LOCALE_IDS) {
      expect(offersInfoPage('impressum', locale), locale).toBe(locale === 'de');
      for (const page of ['privacy', 'terms', 'help', 'accessibility'] as const) expect(offersInfoPage(page, locale)).toBe(true);
    }
  });

  it('the accessibility statement gives the support address and names no representative (D81)', () => {
    for (const locale of LOCALE_IDS) {
      const text = readFileSync(resolve(generated, 'accessibility-statement', `${locale}.json`), 'utf8');
      expect(text, locale).toContain(operator.email);
      expect(text.toLowerCase(), locale).not.toContain('representative');
    }
  });
});
