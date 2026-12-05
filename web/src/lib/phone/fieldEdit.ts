// What the browser did to the field, as an edit the engine understands. The browser has already changed its own text;
// the engine gets the text and selection from before, so it decides the mask and the caret. Pure.

import type { EditAction } from '../../../phone-engine/src/engine';

/** The field just before the key (the `beforeinput` event). */
export interface FieldBefore {
  readonly text: string;
  readonly start: number;
  readonly end: number;
  readonly inputType: string;
}

export interface FieldAfter {
  readonly text: string;
  readonly caret: number;
}

export interface FieldEdit {
  readonly text: string;
  readonly start: number;
  readonly end: number;
  readonly replacement: string;
  readonly action: EditAction;
}

const PASTES: ReadonlySet<string> = new Set(['insertFromPaste', 'insertFromDrop', 'insertFromYank', 'insertFromPasteAsQuotation']);

/** The whole text as it is now: autofill, and any change that cannot be told from the selection. */
export function wholeEdit(after: FieldAfter): FieldEdit {
  return { text: after.text, start: after.caret, end: after.caret, replacement: after.text, action: 'replaceAll' };
}

/** Whether `after` is `before` with the part from `start` to `end` replaced by something. */
function replacedOnly(before: string, start: number, end: number, after: string): boolean {
  const tail = before.length - end;
  return after.length >= start + tail && after.startsWith(before.slice(0, start)) && after.endsWith(before.slice(end));
}

export function fieldEdit(before: FieldBefore | null, after: FieldAfter): FieldEdit {
  if (before === null) return wholeEdit(after);
  const { text, start, end, inputType } = before;
  if (inputType.startsWith('delete')) {
    if (start === end && inputType === 'deleteContentBackward') return { text, start, end, replacement: '', action: 'backspace' };
    if (start === end && inputType === 'deleteContentForward') return { text, start, end, replacement: '', action: 'deleteForward' };
    // A selection, a word or a line: what is gone starts where the caret is now.
    const removed = text.length - after.text.length;
    const from = start === end ? after.caret : start;
    const to = start === end ? after.caret + removed : end;
    if (removed >= 0 && to <= text.length && text.slice(0, from) + text.slice(to) === after.text) {
      return { text, start: from, end: to, replacement: '', action: start === end ? 'cut' : 'backspace' };
    }
    return wholeEdit(after);
  }
  if (!inputType.startsWith('insert') || !replacedOnly(text, start, end, after.text)) return wholeEdit(after);
  const replacement = after.text.slice(start, after.text.length - (text.length - end));
  // Several characters at once are a suggestion of the keyboard or a filled number, complete like a paste.
  const action: EditAction = PASTES.has(inputType) ? 'paste' : replacement.length > 1 ? 'autofill' : 'insert';
  return { text, start, end, replacement, action };
}

/** The same edit for the confirmation: its text never moves the country, so a complete number keeps its own plus. */
export function confirmEdit(edit: FieldEdit): FieldEdit {
  if (edit.action === 'replaceAll') return { ...edit, start: 0, end: edit.text.length, action: 'insert' };
  return edit.action === 'paste' || edit.action === 'autofill' ? { ...edit, action: 'insert' } : edit;
}
