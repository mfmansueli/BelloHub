import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { assertFails, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import type { RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc } from 'firebase/firestore';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';

import { firestoreOf } from './modular.js';

// The existing Firebase project `bello-hub` may receive ONLY these rules until a human creates dev and staging (H4).
// If this test fails, someone loosened the production rules.

const read = (relative: string): string => readFileSync(fileURLToPath(new URL(relative, import.meta.url)), 'utf8');
const stripComments = (rules: string): string => rules.replace(/\/\/.*$/gm, '');

describe('production rules (firebase/rules/prod)', () => {
  const firestoreRules = read('../../../rules/prod/firestore.rules');
  const storageRules = read('../../../rules/prod/storage.rules');

  it('contains exactly one allow statement and it is "if false"', () => {
    for (const rules of [firestoreRules, storageRules]) {
      const allows = stripComments(rules).match(/allow[^;]*;/g) ?? [];
      expect(allows).toHaveLength(1);
      expect(allows[0]).toMatch(/^allow read, write: if false;$/);
    }
  });

  it('has no index and no function that could be deployed with it', () => {
    const indexes = JSON.parse(read('../../../rules/prod/firestore.indexes.json')) as { indexes: unknown[]; fieldOverrides: unknown[] };
    expect(indexes.indexes).toEqual([]);
    expect(indexes.fieldOverrides).toEqual([]);
    const prodConfig = JSON.parse(read('../../../firebase.prod.json')) as Record<string, unknown>;
    expect(Object.keys(prodConfig).sort()).toEqual(['firestore', 'storage']);
    expect(prodConfig).not.toHaveProperty('functions');
    expect(prodConfig).not.toHaveProperty('hosting');
  });

  it('points only at the deny-all files', () => {
    const prodConfig = JSON.parse(read('../../../firebase.prod.json')) as {
      firestore: { rules: string; indexes: string };
      storage: { rules: string };
    };
    expect(prodConfig.firestore.rules).toBe('rules/prod/firestore.rules');
    expect(prodConfig.firestore.indexes).toBe('rules/prod/firestore.indexes.json');
    expect(prodConfig.storage.rules).toBe('rules/prod/storage.rules');
  });
});

describe('the default project cannot reach the cloud by accident', () => {
  it('makes a demo project the default, so a bare "firebase deploy" fails', () => {
    const rc = JSON.parse(read('../../../.firebaserc')) as { projects: Record<string, string> };
    expect(rc.projects.default).toMatch(/^demo-/);
  });

  it('keeps the real project reachable only by explicit aliases (deny-all target and the dev target, D43)', () => {
    const rc = JSON.parse(read('../../../.firebaserc')) as { projects: Record<string, string> };
    expect(rc.projects['bello-hub-deny-all']).toBe('bello-hub');
    expect(rc.projects.dev).toBe('bello-hub');
    const aliases = Object.entries(rc.projects).filter(([, id]) => id === 'bello-hub').map(([alias]) => alias).sort();
    expect(aliases).toEqual(['bello-hub-deny-all', 'dev']);
  });

  it('keeps the production alias a placeholder until the owner sends the project (D78), and never the dev project', () => {
    const rc = JSON.parse(read('../../../.firebaserc')) as { projects: Record<string, string> };
    const prod = rc.projects.prod ?? '';
    expect(prod).not.toBe('bello-hub');
    if (prod.startsWith('demo-')) {
      // scripts/deploy-firebase.sh refuses a demo- id, so "deploy prod" cannot run before LP-07.
      expect(prod).toBe('demo-production-project-not-set');
    } else {
      // functions/src/http/callable.ts accepts *.web.app and *.firebaseapp.com only for site ids with this prefix.
      expect(prod).toMatch(/^bello-?hub/);
    }
  });
});

describe('the production parameters template (functions/.env.prod)', () => {
  const parse = (text: string): Map<string, string> =>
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
  const dev = parse(read('../../.env.bello-hub'));
  const prod = parse(read('../../.env.prod'));

  it('declares every parameter the dev project has, so none is forgotten at the switch', () => {
    expect([...dev.keys()].filter((key) => !prod.has(key))).toEqual([]);
  });

  it('verifies purchases against the App Store production environment and keeps the reply-to address (D64, D79)', () => {
    expect(prod.get('APPLE_ENVIRONMENT')).toBe('Production');
    expect(prod.get('EMAIL_REPLY_TO')).toMatch(/^[^@\s]+@[^@\s]+$/);
    expect(['true', 'false']).toContain(prod.get('ENFORCE_APP_CHECK'));
    expect(prod.get('WEB_BASE_URL')).toBe('https://bellohub.app');
  });

  it('holds no secret: the secrets live in Secret Manager', () => {
    for (const secret of ['PHONE_HASH_PEPPER', 'EMAIL_API_KEY', 'APPLE_SIGNIN_PRIVATE_KEY']) {
      expect(prod.has(secret)).toBe(false);
    }
  });
});

describe('the production Firestore rules behave as deny all on the emulator', () => {
  let env: RulesTestEnvironment;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: 'demo-bellohub-prod',
      firestore: { rules: read('../../../rules/prod/firestore.rules') }
    });
  });

  afterAll(async () => {
    await env.cleanup();
  });

  it('refuses reads and writes of everyone, even a signed-in professional and even her own documents', async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(firestoreOf(context), 'publicProfiles/maria'), { displayName: 'Maria' });
    });
    for (const db of [firestoreOf(env.authenticatedContext('u1')), firestoreOf(env.unauthenticatedContext())]) {
      await assertFails(getDoc(doc(db, 'publicProfiles/maria')));
      await assertFails(setDoc(doc(db, 'accounts/u1'), { locale: 'en' }));
    }
  });
});
