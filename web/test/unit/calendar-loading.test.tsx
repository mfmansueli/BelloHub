// @vitest-environment jsdom
import { render } from 'preact';
import { act } from 'preact/test-utils';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { Calendar } from '../../src/components/Calendar';
import en from '../../src/i18n/en.json';
import { languageStore, makeTranslate } from '../../src/i18n';
import { Formatter } from '../../src/lib/format';

// Bk-4's month while the free days load (owner report 2026-11-25): a loading month must never look like a month with
// no free time. Days from today on are neutral and not choosable, past days stay dim, the grid is busy and a line says
// the page is looking; when the answer arrives the free days light up.

const TODAY = '2026-11-25';
const FREE = new Set(['2026-11-26', '2026-11-28']);
const formatter = new Formatter({ localeId: 'en', regionCode: 'BR', timeZone: 'America/Sao_Paulo', currency: 'BRL' });

let host: HTMLDivElement;

beforeEach(() => {
  languageStore.update((state) => ({ ...state, ready: true, t: makeTranslate(en, 'en') }));
  host = document.createElement('div');
  document.body.append(host);
});

afterEach(() => {
  render(null, host);
  host.remove();
});

function show(loading: boolean, onSelect: (day: string) => void = () => undefined): void {
  // A synchronous callback: preact's act flushes the render before it returns.
  void act(() => {
    render(
      <Calendar
        year={2026}
        month={11}
        formatter={formatter}
        selected={null}
        today={TODAY}
        loading={loading}
        isAvailable={(day) => FREE.has(day)}
        onSelect={onSelect}
        onMonth={() => undefined}
        canPrev={false}
        canNext
      />,
      host,
    );
  });
}

const day = (key: string): HTMLButtonElement => {
  const button = host.querySelector<HTMLButtonElement>(`[data-day="${key}"]`);
  if (button === null) throw new Error(`no day ${key}`);
  return button;
};
const grid = (): Element | null => host.querySelector('[role="grid"]');
const status = (): Element | null => host.querySelector('[role="status"]');

describe('Calendar while the free days load', () => {
  it('shows days from today on as neutral, never as unavailable', () => {
    show(true);
    for (const key of ['2026-11-25', '2026-11-26', '2026-11-27', '2026-11-30']) {
      expect(day(key).getAttribute('aria-disabled')).toBeNull();
      expect(day(key).dataset['state']).toBe('pending');
      expect(day(key).classList.contains('pending')).toBe(true);
      expect(day(key).getAttribute('aria-label')).not.toMatch(/unavailable/);
    }
  });

  it('keeps past days dim and unavailable', () => {
    show(true);
    expect(day('2026-11-24').getAttribute('aria-disabled')).toBe('true');
    expect(day('2026-11-24').dataset['state']).toBe('closed');
    expect(day('2026-11-01').getAttribute('aria-label')).toMatch(/unavailable/);
  });

  it('marks the grid busy and says it is looking, in a status line', () => {
    show(true);
    expect(grid()?.getAttribute('aria-busy')).toBe('true');
    expect(status()?.textContent).toBe('Looking for free times…');
  });

  it('cannot choose a day yet', () => {
    const onSelect = vi.fn();
    show(true, onSelect);
    day('2026-11-26').click();
    expect(onSelect).not.toHaveBeenCalled();
  });

  it('puts the keyboard stop on today, not on the 1st', () => {
    show(true);
    expect(day('2026-11-25').tabIndex).toBe(0);
    expect(day('2026-11-01').tabIndex).toBe(-1);
  });
});

describe('Calendar when the free days arrive', () => {
  it('lights the free days up and dims the others', () => {
    show(true);
    show(false);
    expect(day('2026-11-26').getAttribute('aria-disabled')).toBeNull();
    expect(day('2026-11-26').dataset['state']).toBe('free');
    expect(day('2026-11-27').getAttribute('aria-disabled')).toBe('true');
    expect(day('2026-11-27').getAttribute('aria-label')).toMatch(/unavailable/);
    expect(host.querySelector('.cal-day.pending')).toBeNull();
  });

  it('is no longer busy, and the status line is empty but still in the page', () => {
    show(true);
    show(false);
    expect(grid()?.getAttribute('aria-busy')).toBeNull();
    expect(status()).not.toBeNull();
    expect(status()?.textContent).toBe('');
  });

  it('chooses a free day', () => {
    const onSelect = vi.fn();
    show(false, onSelect);
    day('2026-11-26').click();
    day('2026-11-27').click();
    expect(onSelect).toHaveBeenCalledTimes(1);
    expect(onSelect).toHaveBeenCalledWith('2026-11-26');
  });

  it('puts the keyboard stop on the first free day', () => {
    show(false);
    expect(day('2026-11-26').tabIndex).toBe(0);
  });
});
