// @vitest-environment jsdom
// The browser's Back inside a form (app/formHistory.ts): steps go back one by one, and answers are never lost unasked.

import { render } from 'preact';
import { act } from 'preact/test-utils';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { placeOf, useFormHistory, type FormHistory } from '../../src/app/formHistory';
import { navigate } from '../../src/app/router';

const PATH = '/f/AAAAAAAAAAAAAAAAAAAAAA';
let host: HTMLDivElement;
let form: FormHistory<string>;
const onLeave = vi.fn();

function Probe({ answers }: { answers: boolean }): null {
  form = useFormHistory({ first: 'intro', same: (a, b) => a === b, hasAnswers: answers, onLeave });
  return null;
}

const show = (answers: boolean): void => {
  void act(() => {
    render(<Probe answers={answers} />, host);
  });
};

const run = (change: () => void): void => {
  void act(change);
};

/** The browser's own Back or Forward: jsdom tells the page in a later task, as a browser does. */
async function travel(go: () => void): Promise<void> {
  const arrived = new Promise((resolve) => {
    window.addEventListener('popstate', resolve, { once: true });
  });
  await act(async () => {
    go();
    await arrived;
  });
}
const back = (): Promise<void> => travel(() => { window.history.back(); });

beforeEach(() => {
  onLeave.mockClear();
  window.scrollTo = (): void => undefined;
  window.history.pushState(null, '', '/before');
  window.history.pushState(null, '', PATH);
  host = document.createElement('div');
  document.body.append(host);
});

afterEach(() => {
  void act(() => {
    render(null, host);
  });
  host.remove();
});

describe('useFormHistory', () => {
  it('Back shows the step before, Forward the step after, and the address never changes', async () => {
    show(false);
    run(() => { form.move('q1'); });
    show(true);
    run(() => { form.move('q2'); });
    expect(form.step).toBe('q2');
    await back();
    expect(form.step).toBe('q1');
    await travel(() => { window.history.forward(); });
    expect(form.step).toBe('q2');
    expect(window.location.href.endsWith(PATH)).toBe(true);
  });

  it('an entry holds one number and nothing else', () => {
    show(true);
    run(() => { form.move('a question'); });
    expect(window.history.state).toEqual({ bhStep: 2 });
  });

  it('going back with the page itself uses the same entries, so Back never repeats a step', async () => {
    show(true);
    run(() => { form.move('q1'); });
    run(() => { form.move('q2'); });
    await travel(() => { form.move('q1'); });
    expect(form.step).toBe('q1');
    expect(placeOf(window.history.state)).toBe(2);
    await back();
    expect(form.step).toBe('intro');
  });

  it('Back under the first step with answers asks; staying returns to it', async () => {
    show(false);
    run(() => { form.move('q1'); });
    show(true);
    await back();
    await back();
    expect(form.asking).toBe(true);
    expect(form.step).toBe('intro');
    run(() => { form.stay(); form.stay(); });
    expect(form.asking).toBe(false);
    expect(placeOf(window.history.state)).toBe(1);
    expect(onLeave).not.toHaveBeenCalled();
  });

  it('a jump over the steps lands on the first one, and a quick second Back still asks', async () => {
    show(true);
    run(() => { form.move('q1'); });
    run(() => { form.move('q2'); });
    await travel(() => { window.history.go(-3); });
    expect(form.asking).toBe(true);
    expect(form.step).toBe('intro');
    run(() => { form.stay(); });
    await back();
    expect(form.asking).toBe(true);
  });

  it('leaving forgets the answers and goes to the page before', async () => {
    show(true);
    await back();
    expect(form.asking).toBe(true);
    await travel(() => { form.leave(); });
    expect(onLeave).toHaveBeenCalledTimes(1);
    expect(window.location.pathname).toBe('/before');
  });

  it('Back under the first step without answers leaves at once', async () => {
    show(false);
    run(() => { form.move('q1'); });
    await back();
    const left = new Promise<void>((resolve) => {
      window.addEventListener('popstate', () => { if (window.location.pathname === '/before') resolve(); });
    });
    window.history.back();
    await left;
    expect(form.asking).toBe(false);
  });

  it('a link of the page itself asks first, and goes on when she leaves', () => {
    show(true);
    run(() => { navigate('/accessibility'); });
    expect(form.asking).toBe(true);
    expect(window.location.pathname).toBe(PATH);
    run(() => { form.leave(); });
    expect(window.location.pathname).toBe('/accessibility');
  });

  it('the skip link is not a step', async () => {
    show(true);
    run(() => { form.move('q1'); });
    await travel(() => { window.location.hash = 'main'; });
    expect(form.step).toBe('q1');
    expect(placeOf(window.history.state)).toBe(2);
  });

  it('a refresh or a closed tab warns only with answers', () => {
    const unload = (): boolean => {
      const event = new Event('beforeunload', { cancelable: true });
      window.dispatchEvent(event);
      return event.defaultPrevented;
    };
    show(false);
    expect(unload()).toBe(false);
    show(true);
    expect(unload()).toBe(true);
    show(false);
    expect(unload()).toBe(false);
  });

  it('once sent, the trail is folded: one Back leaves', async () => {
    show(true);
    run(() => { form.move('q1'); });
    run(() => { form.move('q2'); });
    await travel(() => { form.finish(); });
    show(false);
    expect(placeOf(window.history.state)).toBe(0);
    await back();
    expect(window.location.pathname).toBe('/before');
  });

  it('once the link ended, Back asks and shows no question', async () => {
    show(true);
    run(() => { form.move('q1'); });
    run(() => { form.move('q2'); });
    await travel(() => { form.end(); });
    expect(form.step).toBe('q2');
    await back();
    expect(form.asking).toBe(true);
  });

  it('a page that comes back on a later step, with its answers gone, returns to the first entry', async () => {
    show(true);
    run(() => { form.move('q1'); });
    void act(() => {
      render(null, host);
    });
    const arrived = new Promise((resolve) => {
      window.addEventListener('popstate', resolve, { once: true });
    });
    show(false);
    await arrived;
    expect(placeOf(window.history.state)).toBe(0);
    expect(form.step).toBe('intro');
  });

  it('reads only its own entries', () => {
    expect(placeOf(null)).toBeNull();
    expect(placeOf({ other: 1 })).toBeNull();
    expect(placeOf({ bhStep: 'x' })).toBeNull();
    expect(placeOf({ bhStep: -1 })).toBeNull();
    expect(placeOf({ bhStep: 3 })).toBe(3);
  });
});
