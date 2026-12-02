// Captures the client's web pages for the standard prototype (design/prototype/app). Not part of the web test suite:
// scripts/prototype.sh web runs it, with the Playwright, the mock API and the e2e bundle of web/. Playwright starts the
// mock on its own port and stops it at the end, so no server is left running.

import { resolve } from 'node:path';

import { defineConfig } from '../../../../web/node_modules/@playwright/test/index.mjs';

const port = Number(process.env['PROTOTYPE_PORT'] ?? 4327);
const web = resolve(import.meta.dirname, '../../../../web');

export default defineConfig({
  testDir: import.meta.dirname,
  outputDir: resolve(web, 'test-results/prototype'),
  fullyParallel: true,
  workers: 4,
  timeout: 90_000,
  expect: { timeout: 10_000 },
  reporter: [['list']],
  use: {
    browserName: 'chromium',
    baseURL: `http://127.0.0.1:${port}`,
    locale: 'pt-BR',
    timezoneId: 'America/Sao_Paulo',
    colorScheme: 'light',
    contextOptions: { reducedMotion: 'reduce' },
    // The same point size as the app's phone pictures.
    viewport: { width: 402, height: 874 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  },
  webServer: {
    command: 'npx tsx test/mock-server/main.ts --serve-dist dist-e2e',
    cwd: web,
    url: `http://127.0.0.1:${port}/__test/waitlist`,
    reuseExistingServer: false,
    timeout: 60_000,
    env: { PORT: String(port) },
  },
});
