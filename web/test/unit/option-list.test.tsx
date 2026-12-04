// @vitest-environment jsdom
// D163 on the site: the options of a question are a list with a check, native radios and checkboxes. What the chips
// could do stays: one tap chooses, "none" clears the others, and choosing the chosen answer again takes it back.
import { render } from 'preact';
import { act } from 'preact/test-utils';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import type { FormQuestion } from '../../src/api/types';
import type { AnswerValue } from '../../src/crypto/envelope';
import { setLanguage } from '../../src/i18n';
import { QuestionCard } from '../../src/routes/form/QuestionCard';

const OPTIONS = ['none', 'latex', 'nuts'].map((value) => ({ value, label: { en: value } }));
let host: HTMLDivElement;

beforeEach(async () => {
  await setLanguage('en');
  host = document.createElement('div');
  document.body.append(host);
});

afterEach(() => {
  render(null, host);
  host.remove();
});

function show(kind: FormQuestion['kind'], value: AnswerValue | undefined): (next: AnswerValue | undefined) => void {
  const onChange = vi.fn<(next: AnswerValue | undefined) => void>();
  const question: FormQuestion = { key: 'allergies', kind, label: { en: 'Allergies?' }, options: OPTIONS };
  void act(() => {
    render(<QuestionCard question={question} value={value} onChange={onChange} pageDefault="en" showError={false} />, host);
  });
  return onChange;
}

const option = (value: string): HTMLInputElement => {
  const input = host.querySelector<HTMLInputElement>(`[data-testid="answer-allergies-${value}"]`);
  if (input === null) throw new Error(`no option ${value}`);
  return input;
};
const press = (value: string): void => {
  void act(() => { option(value).click(); });
};

describe('options of a question', () => {
  it('one of several: radios in a named group, the chosen one checked', () => {
    show('choice', 'latex');
    expect(host.querySelector('[role="radiogroup"]')?.getAttribute('aria-label')).toBe('Allergies?');
    expect(OPTIONS.map(({ value }) => [option(value).type, option(value).checked])).toEqual([['radio', false], ['radio', true], ['radio', false]]);
    expect(host.querySelector('.chip')).toBeNull();
  });

  it('one of several: a tap chooses, and only once', () => {
    const onChange = show('choice', 'latex');
    press('nuts');
    expect(vi.mocked(onChange).mock.calls).toEqual([['nuts']]);
  });

  it('one of several: choosing the chosen answer again takes it back', () => {
    const onChange = show('choice', 'latex');
    press('latex');
    expect(vi.mocked(onChange).mock.calls).toEqual([[undefined]]);
  });

  it('several: checkboxes, each adds or removes itself, the last one leaves the question empty', () => {
    const onChange = show('multiChoice', ['latex']);
    expect(option('latex').type).toBe('checkbox');
    press('nuts');
    press('latex');
    expect(vi.mocked(onChange).mock.calls).toEqual([[['latex', 'nuts']], [undefined]]);
  });

  it('several: "none" clears the others', () => {
    const onChange = show('multiChoice', ['latex', 'nuts']);
    press('none');
    expect(vi.mocked(onChange).mock.calls).toEqual([[['none']]]);
  });

  it('the check is a drawing: the native control says it', () => {
    show('choice', 'latex');
    for (const mark of Array.from(host.querySelectorAll('.mark'))) expect(mark.getAttribute('aria-hidden')).toBe('true');
  });
});
