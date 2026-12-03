// A masked phone input on a real <input>: the browser changes its text first, the engine answers the text and the caret
// that should be there, and both are written in the same task, so nothing flickers and the caret never jumps. While a
// keyboard composes, the field is left alone. Undo is the field's own (lib/phone/fieldHistory.ts).

import type { RefObject, TargetedInputEvent, TargetedKeyboardEvent } from 'preact';
import { useCallback, useEffect, useLayoutEffect, useRef } from 'preact/hooks';

import type { EditAction, EditResult } from '../../../phone-engine/src/engine';
import { callingCodeOfCountry } from '../../lib/phone/countries';
import type { PhoneEntry } from '../../lib/phone/entry';
import { confirmEdit, fieldEdit, wholeEdit, type FieldBefore, type FieldEdit } from '../../lib/phone/fieldEdit';
import { FieldHistory, type FieldMoment } from '../../lib/phone/fieldHistory';
import { phones } from '../../lib/phone/phones';
import { usePhoneEngine } from './usePhoneEngine';

interface Options {
  readonly entry: PhoneEntry;
  readonly onChange: (entry: PhoneEntry) => void;
  /** The confirmation follows the country of the first field and never changes it. */
  readonly confirms: boolean;
  /** Where the field goes back to when a shared code ("+1") that left it with no country is deleted. */
  readonly suggested: string | null;
}

export interface PhoneInput {
  readonly ref: RefObject<HTMLInputElement>;
  readonly engine: ReturnType<typeof usePhoneEngine>['engine'];
  /** She picked a country in the list. The answer is the field after it: a text with its own code keeps its country. */
  readonly choose: (country: string) => PhoneEntry;
  readonly handlers: {
    readonly onInput: (event: TargetedInputEvent<HTMLInputElement>) => void;
    readonly onKeyDown: (event: TargetedKeyboardEvent<HTMLInputElement>) => void;
    readonly onFocus: () => void;
  };
}

const KEEP: Pick<FieldEdit, 'replacement' | 'action'> = { replacement: '', action: 'insert' };

export function usePhoneInput({ entry, onChange, confirms, suggested }: Options): PhoneInput {
  const ref = useRef<HTMLInputElement>(null);
  // What the listeners read: the newest entry, also between a change and its render.
  const live = useRef(entry);
  live.current = entry;
  const emit = useRef(onChange);
  emit.current = onChange;
  const history = useRef(new FieldHistory()).current;
  const before = useRef<FieldBefore | null>(null);
  const composing = useRef(false);
  /** The text of a paste or autofill that came before its data: it is complete, so its code may move to the control. */
  const complete = useRef<string | null>(null);

  const moment = (): FieldMoment => {
    const input = ref.current;
    const end = live.current.text.length;
    return { entry: live.current, start: input?.selectionStart ?? end, end: input?.selectionEnd ?? end };
  };

  /** Shows a result now: the field first (text and caret together), then the form's state. */
  const show = (next: PhoneEntry, start: number, end: number): void => {
    const input = ref.current;
    if (input !== null && input.value !== next.text) input.value = next.text;
    if (input !== null && document.activeElement === input) input.setSelectionRange(start, end);
    if (next.text === live.current.text && next.country === live.current.country && next.chosen === live.current.chosen) return;
    live.current = next;
    emit.current(next);
  };

  const onReady = useCallback((): void => {
    if (composing.current || live.current.text === '') return;
    const { text } = live.current;
    const now = moment();
    const whole = complete.current === text;
    complete.current = null;
    apply(whole ? wholeEdit({ text, caret: now.end }) : { text, start: now.end, end: now.end, ...KEEP }, live.current);
  }, []);

  const code = callingCodeOfCountry(entry.country);
  const { engine, need, retry } = usePhoneEngine(code, onReady);

  /** One edit through the engine, with the country and the choice it starts from. */
  function apply(raw: FieldEdit, from: PhoneEntry): void {
    const edit = confirms ? confirmEdit(raw) : raw;
    // Not the state: this also runs the moment the engine arrives, before the render that shows it.
    const answer: EditResult | undefined = phones.current()?.edit({ ...edit, country: from.country, chosen: from.chosen, suggested });
    if (answer === undefined) {
      // No engine yet: the text as the browser has it, and nothing is lost.
      const text = edit.text.slice(0, edit.start) + edit.replacement + edit.text.slice(edit.end);
      const plain = edit.action === 'replaceAll' ? edit.replacement : text;
      const caret = edit.action === 'replaceAll' ? edit.end : edit.start + edit.replacement.length;
      remember(edit.action, plain);
      show({ ...from, text: plain }, caret, caret);
      return;
    }
    const next = confirms ? { ...from, text: answer.text } : { text: answer.text, country: answer.country, chosen: answer.chosen };
    show(next, answer.start, answer.end);
    if (answer.needsData !== null) {
      remember(edit.action, answer.text);
      need(answer.needsData);
    }
  }

  const remember = (action: EditAction, text: string): void => {
    complete.current = action === 'paste' || action === 'autofill' || action === 'replaceAll' ? text : null;
  };

  // The country of the first field changed: the confirmation shows the same digits in its format.
  useEffect(() => {
    if (confirms) onReady();
  }, [confirms, entry.country, onReady]);

  const choose = (country: string): PhoneEntry => {
    history.record(moment());
    const { text } = live.current;
    const picked: PhoneEntry = { text, country, chosen: true };
    const end = text.length;
    apply({ text, start: end, end, ...KEEP }, picked);
    return live.current;
  };

  const restore = (found: FieldMoment | null): void => {
    if (found === null) return;
    complete.current = null;
    const next = confirms ? { ...live.current, text: found.entry.text } : found.entry;
    show(next, found.start, found.end);
  };

  const beforeInput = (event: InputEvent): void => {
     const input = ref.current;
     if (input === null || composing.current || event.isComposing) {
       before.current = null;
       return;
     }
     if (event.inputType === 'historyUndo' || event.inputType === 'historyRedo') {
       // The browser's own undo holds texts without their mask.
       event.preventDefault();
       restore(event.inputType === 'historyUndo' ? history.undo(moment()) : history.redo(moment()));
       return;
     }
     before.current = {
       text: live.current.text,
       start: input.selectionStart ?? input.value.length,
       end: input.selectionEnd ?? input.value.length,
       inputType: event.inputType,
     };
  };

  const compositionStart = (): void => {
    composing.current = true;
    history.record(moment());
  };

  const compositionEnd = (): void => {
    composing.current = false;
    const input = ref.current;
    if (input !== null) apply(wholeEdit({ text: input.value, caret: input.selectionStart ?? input.value.length }), live.current);
  };

  // Listened to on the element: Preact names an event by its `on` property, and these have none in every browser.
  const native = useRef({ beforeInput, compositionStart, compositionEnd });
  native.current = { beforeInput, compositionStart, compositionEnd };
  useLayoutEffect(() => {
    const input = ref.current;
    if (input === null) return;
    const onBefore = (event: InputEvent): void => {
      native.current.beforeInput(event);
    };
    const onStart = (): void => {
      native.current.compositionStart();
    };
    const onEnd = (): void => {
      native.current.compositionEnd();
    };
    input.addEventListener('beforeinput', onBefore);
    input.addEventListener('compositionstart', onStart);
    input.addEventListener('compositionend', onEnd);
    return () => {
      input.removeEventListener('beforeinput', onBefore);
      input.removeEventListener('compositionstart', onStart);
      input.removeEventListener('compositionend', onEnd);
    };
  }, []);

  return {
    ref,
    engine,
    choose,
    handlers: {
      onInput: (event) => {
        const input = event.currentTarget;
        if (composing.current || event.isComposing) {
          before.current = null;
          show({ ...live.current, text: input.value }, input.selectionStart ?? 0, input.selectionEnd ?? 0);
          return;
        }
        const known = before.current;
        before.current = null;
        history.record({ entry: live.current, start: known?.start ?? live.current.text.length, end: known?.end ?? live.current.text.length });
        apply(fieldEdit(known, { text: input.value, caret: input.selectionStart ?? input.value.length }), live.current);
      },
      onKeyDown: (event) => {
        // Writing the value makes the browser forget its undo, so the keys are the field's own.
        if (!(event.metaKey || event.ctrlKey) || event.altKey) return;
        const key = event.key.toLowerCase();
        const redo = (key === 'z' && event.shiftKey) || key === 'y';
        if (!redo && key !== 'z') return;
        event.preventDefault();
        restore(redo ? history.redo(moment()) : history.undo(moment()));
      },
      onFocus: retry,
    },
  };
}
