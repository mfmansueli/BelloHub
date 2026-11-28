// @vitest-environment jsdom
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

import { render } from 'preact';
import { act } from 'preact/test-utils';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';

import { Button, buttonClass, type ButtonVariant } from '../../src/components/Button';

// D107 / D109: the booking pages use the app's four button levels, owned by Button.tsx alone, and no screen builds a
// button look by hand.

const LEVELS: Record<ButtonVariant, string> = {
  primary: 'btn btn-primary',
  secondary: 'btn btn-secondary',
  tertiary: 'btn btn-tertiary',
  hero: 'btn btn-hero',
  link: 'link-button',
  destructive: 'btn btn-destructive',
  destructiveConfirm: 'btn btn-destructive-confirm',
};

let host: HTMLDivElement;

beforeEach(() => {
  host = document.createElement('div');
  document.body.append(host);
});

afterEach(() => {
  render(null, host);
  host.remove();
});

describe('button levels', () => {
  it('every level has its one class list; the link level has no button frame', () => {
    for (const [variant, classes] of Object.entries(LEVELS) as [ButtonVariant, string][]) {
      expect(buttonClass(variant)).toBe(classes);
    }
    expect(buttonClass('secondary', true)).toBe('btn btn-secondary btn-inline');
    expect(buttonClass('link', true)).toBe('link-button');
  });

  it('every level is styled, and the destructive ones use the measured coral and red tokens', () => {
    // Tests run from web/ (npm test).
    const css = readFileSync(resolve(process.cwd(), 'src/styles/components.css'), 'utf8');
    for (const variant of ['primary', 'secondary', 'tertiary', 'hero', 'destructive', 'destructive-confirm']) {
      expect(css).toMatch(new RegExp(`\\.btn-${variant}\\s*\\{`));
    }
    expect(css).toMatch(/\.btn-primary\s*\{[^}]*color:\s*var\(--on-action\)/);
    expect(css).toMatch(/\.btn-destructive\s*\{[^}]*color:\s*var\(--coral-text\)/);
    expect(css).toMatch(/\.btn-destructive-confirm\s*\{[^}]*background:\s*var\(--destructive-fill\);\s*color:\s*var\(--on-destructive\)/);
  });

  it('a disclosure button says whether its region is open', () => {
    void act(() => {
      render(<Button variant="secondary" expanded={false} controls="why" testId="why">Why</Button>, host);
    });
    const button = host.querySelector('button');
    expect(button?.getAttribute('aria-expanded')).toBe('false');
    expect(button?.getAttribute('aria-controls')).toBe('why');
    expect(button?.className).toBe('btn btn-secondary');
  });

  it('no screen writes a button class by hand', () => {
    const files = import.meta.glob('../../src/{routes,components}/**/*.tsx', { query: '?raw', import: 'default', eager: true });
    expect(Object.keys(files).length).toBeGreaterThan(20);
    for (const [path, source] of Object.entries(files)) {
      if (path.endsWith('/Button.tsx')) continue;
      expect(source as string, path).not.toMatch(/class="btn\b|class=\{?["'`][^"'`]*\bbtn-(primary|secondary|tertiary|hero)/);
      expect(source as string, path).not.toMatch(/<(button|a)\b[^>]*class="link-button/);
    }
  });
});
