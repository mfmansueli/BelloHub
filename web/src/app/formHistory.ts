// The browser's Back inside a form, and leaving it with answers written (docs/10 section 5).
//
// The answers of a form live in its component only, so leaving the page loses them. Each step is an entry of the
// browser's history: Back (the button, the key, the edge swipe, Android's gesture) goes to the step before. Under the
// first step there is one more entry that shows nothing of its own, the guard: reaching it with answers written asks
// before leaving, and without answers leaves at once. The guard is needed because iOS Safari and the in-app browsers
// never show `beforeunload`; where it exists, it asks on a refresh, a closed tab and a jump over the guard.
//
// The URL never changes, and an entry holds one number, its place in the trail: the browser may keep history entries
// on disk, so no answer and no question is ever put there. A page that comes back with a place but no answers (a
// refresh) goes to the first entry. Nothing is stored, and nothing here needs storage or a pop-up, so the in-app
// browsers behave the same.

import { useEffect, useLayoutEffect, useRef, useState } from 'preact/hooks';

import { guardLeaving } from './router';

const PLACE = 'bhStep';

/** The place an entry of this trail holds, or null for any other entry (the skip link's, another page's). */
export function placeOf(state: unknown): number | null {
  if (typeof state !== 'object' || state === null) return null;
  const place = (state as Record<string, unknown>)[PLACE];
  return typeof place === 'number' && Number.isInteger(place) && place >= 0 ? place : null;
}

interface Options<S> {
  readonly first: S;
  readonly same: (a: S, b: S) => boolean;
  /** Something is written that leaving would lose. */
  readonly hasAnswers: boolean;
  /** She chose to leave: forget what is written. */
  readonly onLeave: () => void;
}

export interface FormHistory<S> {
  readonly step: S;
  /** Shows a step: the entry before when it is the one she came from, a new entry otherwise. */
  readonly move: (to: S) => void;
  /**
   * Shows a step in place of the one on the screen, with no new entry: a step that only leads on to the next (the
   * signature's "Done" opening the selfie, D232), so Back from the next one goes to the page before both.
   */
  readonly replace: (to: S) => void;
  /** She is about to lose her answers: the page asks. */
  readonly asking: boolean;
  readonly stay: () => void;
  readonly leave: () => void;
  /** The answers are gone (sent, or answered already): Back leaves the page at once. */
  readonly finish: () => void;
  /** The link ended with answers still on the screen: Back asks, and never goes to a question again. */
  readonly end: () => void;
}

export function useFormHistory<S>({ first, same, hasAnswers, onLeave }: Options<S>): FormHistory<S> {
  const [step, setStep] = useState<S>(first);
  const [asking, setAsking] = useState(false);
  // What the listeners read: always this render's values.
  const live = useRef({ hasAnswers, onLeave });
  live.current = { hasAnswers, onLeave };
  // The trail: steps[0] stands for the guard, steps[1] is the first step. Unarmed, the page has made no entry.
  const trail = useRef({ steps: [first, first], place: 0, armed: false, shown: first, go: null as (() => void) | null }).current;

  const show = (to: S): void => {
    trail.shown = to;
    setStep(to);
  };

  const ask = (go: () => void): void => {
    trail.go = go;
    setAsking(true);
  };

  const arm = (): void => {
    if (trail.armed) return;
    trail.armed = true;
    trail.steps = [first, trail.shown];
    trail.place = 1;
    window.history.replaceState({ [PLACE]: 0 }, '');
    window.history.pushState({ [PLACE]: 1 }, '');
  };

  const move = (to: S): void => {
    if (same(to, trail.shown)) return;
    arm();
    const before = trail.place > 1 ? trail.steps[trail.place - 1] : undefined;
    if (before !== undefined && same(before, to)) {
      trail.place -= 1;
      show(to);
      window.history.back();
      return;
    }
    trail.steps = [...trail.steps.slice(0, trail.place + 1), to];
    trail.place += 1;
    window.history.pushState({ [PLACE]: trail.place }, '');
    show(to);
  };

  const replace = (to: S): void => {
    if (same(to, trail.shown)) return;
    if (trail.armed && trail.place > 0) trail.steps = [...trail.steps.slice(0, trail.place), to];
    show(to);
  };

  const disarm = (): void => {
    trail.armed = false;
    trail.place = 0;
    trail.go = null;
  };

  const leave = (): void => {
    const go = trail.go;
    if (go === null) return;
    disarm();
    setAsking(false);
    live.current.hasAnswers = false;
    live.current.onLeave();
    // Nothing may be behind the guard (a link opened in a new tab): then the empty form stays, and Back closes it.
    show(first);
    go();
  };

  const stay = (): void => {
    // Closing the sheet reports itself again: only the first call counts.
    if (trail.go === null) return;
    trail.go = null;
    setAsking(false);
    if (trail.place > 0) return;
    // A new entry, not `forward()`: that one lands later, and a quick second Back would pass it and lose the answers.
    trail.place = 1;
    trail.steps = [first, trail.shown];
    window.history.pushState({ [PLACE]: 1 }, '');
  };

  const finish = (): void => {
    const back = trail.place;
    const { armed } = trail;
    disarm();
    if (armed && back > 0) window.history.go(-back);
  };

  const end = (): void => {
    arm();
    const extra = trail.place - 1;
    trail.steps = [first, trail.shown];
    trail.place = 1;
    if (extra > 0) window.history.go(-extra);
  };

  useEffect(() => {
    const path = window.location.pathname;
    // A refresh, or a return from another page, lands on a step whose answers are gone: back to the first entry.
    const left = placeOf(window.history.state);
    if (left !== null && left > 0) window.history.go(-left);

    const onPop = (): void => {
      if (!trail.armed || window.location.pathname !== path) return;
      const place = placeOf(window.history.state);
      if (place === null) {
        // The skip link made this entry ("#main"): it stands for the step it was used on.
        window.history.replaceState({ [PLACE]: trail.place }, '');
        return;
      }
      trail.place = place;
      if (place === 0) {
        const back = (): void => {
          window.history.back();
        };
        if (live.current.hasAnswers) {
          // A jump over several steps also ends at the first one.
          show(trail.steps[1] ?? first);
          ask(back);
        } else {
          disarm();
          show(first);
          back();
        }
        return;
      }
      trail.go = null;
      setAsking(false);
      const to = trail.steps[place];
      if (to !== undefined) show(to);
    };
    const onUnload = (event: BeforeUnloadEvent): void => {
      if (live.current.hasAnswers) event.preventDefault();
    };
    window.addEventListener('popstate', onPop);
    window.addEventListener('beforeunload', onUnload);
    const release = guardLeaving((go) => {
      if (!live.current.hasAnswers) return false;
      ask(go);
      return true;
    });
    return () => {
      window.removeEventListener('popstate', onPop);
      window.removeEventListener('beforeunload', onUnload);
      release();
    };
  }, []);

  // A form with one step has nothing to move to: its first answer sets the guard, in the same task as the render, so
  // a Back right after it already asks.
  useLayoutEffect(() => {
    if (hasAnswers) arm();
  }, [hasAnswers]);

  return { step, move, replace, asking, stay, leave, finish, end };
}
