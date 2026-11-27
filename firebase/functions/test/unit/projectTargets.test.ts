import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

// D106: bello-hub is the one Firebase project, production included. These pins keep every deploy pointed at it, keep a
// bare `firebase deploy` harmless, and keep the files the CLI reads for it unambiguous.

const path = (relative: string): string => fileURLToPath(new URL(`../../../${relative}`, import.meta.url));
const read = (relative: string): string => readFileSync(path(relative), 'utf8');

const parseEnv = (text: string): Map<string, string> =>
  new Map(
    text
      .split('\n')
      .map((line) => line.trim())
      .filter((line) => line !== '' && !line.startsWith('#'))
      .map((line) => {
        const at = line.indexOf('=');
        return [line.slice(0, at), line.slice(at + 1)] as [string, string];
      })
  );

describe('the Firebase project targets (.firebaserc, D106)', () => {
  const rc = JSON.parse(read('.firebaserc')) as { projects: Record<string, string> };

  it('makes a demo project the default, so a bare "firebase deploy" cannot reach the cloud', () => {
    expect(rc.projects.default).toMatch(/^demo-/);
  });

  it('has one real alias, prod = bello-hub, and never names the unused project bello-hub-c6f5b', () => {
    expect(rc.projects).toEqual({ default: rc.projects.default, prod: 'bello-hub' });
    expect(Object.values(rc.projects)).not.toContain('bello-hub-c6f5b');
  });

  it('keeps no deploy config beside firebase.json and the emulator-only firebase.test.json', () => {
    // A deny-all config (the old firebase.prod.json) deployed to bello-hub would now lock the live app out.
    const configs = readdirSync(path('.')).filter((name) => /^firebase\..*json$/.test(name)).sort();
    expect(configs).toEqual(['firebase.json', 'firebase.test.json']);
    expect(existsSync(path('rules/prod'))).toBe(false);
  });
});

describe('the parameters of bello-hub (functions/.env.bello-hub)', () => {
  const env = parseEnv(read('functions/.env.bello-hub'));

  it('is the only parameters file of the project: the CLI refuses an alias file beside the project-id file', () => {
    const files = readdirSync(path('functions')).filter((name) => name.startsWith('.env.')).sort();
    expect(files.filter((name) => name !== '.env.local')).toEqual(['.env.bello-hub']);
  });

  it('serves the product domain, replies to the support inbox and never enforces App Check (D43, D64, D79)', () => {
    expect(env.get('WEB_BASE_URL')).toBe('https://bellohub.app');
    expect(env.get('EMAIL_REPLY_TO')).toMatch(/^[^@\s]+@[^@\s]+$/);
    expect(env.get('ENFORCE_APP_CHECK')).toBe('false');
    expect(Number(env.get('EMAIL_DAILY_BUDGET'))).toBeGreaterThan(0);
  });

  it('holds no secret: the secrets live in Secret Manager', () => {
    for (const secret of ['PHONE_HASH_PEPPER', 'EMAIL_API_KEY', 'APPLE_SIGNIN_PRIVATE_KEY']) {
      expect(env.has(secret)).toBe(false);
    }
  });
});
