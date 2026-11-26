// @vitest-environment jsdom
import { render } from 'preact';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';

import { focusAfterNavigation } from '../../src/app/router';
import { Screen, Title } from '../../src/components/Layout';
import en from '../../src/i18n/en.json';
import { languageStore, makeTranslate } from '../../src/i18n';

// A new step moves focus to its heading so a screen reader announces it, and does it in the same task as the render:
// when it waited for the next frame, a client (or Playwright) already typing in the first field lost the focus and
// the text (the rare WebKit timeout on the code step, w3-webcal.md:82). A field that already has focus keeps it.

let host: HTMLDivElement;

beforeEach(() => {
  languageStore.update((state) => ({ ...state, ready: true, t: makeTranslate(en, 'en') }));
  host = document.createElement('div');
  document.body.append(host);
  focusAfterNavigation.pending = true;
});

afterEach(() => {
  render(null, host);
  host.remove();
  focusAfterNavigation.pending = false;
});

describe('Screen focus after a navigation', () => {
  it('puts focus on the heading before the render returns, not a frame later', () => {
    render(
      <Screen>
        <Title>Enter your code</Title>
        <input data-testid="code" />
      </Screen>,
      host,
    );
    expect(document.activeElement?.id).toBe('page-title');
    expect(focusAfterNavigation.pending).toBe(false);
  });

  it('leaves the focus where it is when a field of the new page already has it', () => {
    render(
      <Screen>
        <Title>Enter your code</Title>
        <input data-testid="code" ref={(input) => { input?.focus(); }} />
      </Screen>,
      host,
    );
    expect((document.activeElement as HTMLElement | null)?.dataset['testid']).toBe('code');
  });

  it('does nothing on a render that is not a navigation', () => {
    focusAfterNavigation.pending = false;
    render(
      <Screen>
        <Title>Enter your code</Title>
      </Screen>,
      host,
    );
    expect(document.activeElement).toBe(document.body);
  });
});
