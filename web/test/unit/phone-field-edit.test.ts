// The browser's change as an engine edit, checked against the shared editing fixtures: what a key does in the field is
// what the same key does on the iPhone.

import { describe, expect, it } from 'vitest';

import { fixtures, fullEngine, marked } from '../../phone-engine/test/load';
import { confirmEdit, fieldEdit, wholeEdit, type FieldEdit } from '../../src/lib/phone/fieldEdit';
import { FieldHistory, type FieldMoment } from '../../src/lib/phone/fieldHistory';

const engine = fullEngine();

/** What a browser does to a plain field for this key, and the inputType it reports. */
function browser(before: { text: string; start: number; end: number }, action: string, replacement: string): { inputType: string; text: string; caret: number } {
  const { text, start, end } = before;
  if (action === 'backspace') {
    const from = start === end ? Math.max(0, start - ((text.codePointAt(start - 2) ?? 0) > 0xffff ? 2 : 1)) : start;
    return { inputType: 'deleteContentBackward', text: text.slice(0, from) + text.slice(end), caret: from };
  }
  if (action === 'deleteForward') {
    const to = start === end ? Math.min(text.length, end + 1) : end;
    return { inputType: 'deleteContentForward', text: text.slice(0, start) + text.slice(to), caret: start };
  }
  if (action === 'cut') return { inputType: 'deleteByCut', text: text.slice(0, start) + text.slice(end), caret: start };
  return {
    inputType: action === 'paste' ? 'insertFromPaste' : 'insertText',
    text: text.slice(0, start) + replacement + text.slice(end),
    caret: start + replacement.length,
  };
}

describe('fieldEdit', () => {
  const rows = fixtures.cases.filter((row) => row.kind === 'editing').filter((row) => row.action !== 'replaceAll');

  for (const row of rows) {
    it(`${row.action}: ${row.id}`, () => {
      const before = marked(row.before);
      const after = browser(before, row.action, row.replacement);
      const edit = fieldEdit({ ...before, inputType: after.inputType }, after);
      const answer = engine.edit({ ...edit, country: row.country, chosen: row.chosen, suggested: row.suggested ?? null });
      const expected = marked(row.after);
      expect({ text: answer.text, start: answer.start, country: answer.country, chosen: answer.chosen }).toEqual({
        text: expected.text,
        start: expected.start,
        country: row.countryAfter,
        chosen: row.chosenAfter,
      });
    });
  }

  it('a text with no key before it (autofill) is the whole text', () => {
    expect(fieldEdit(null, { text: '+33 6 12 34 56 78', caret: 17 })).toEqual(wholeEdit({ text: '+33 6 12 34 56 78', caret: 17 }));
  });

  it('a whole line or word removed before the caret is a cut', () => {
    expect(fieldEdit({ text: '(11) 2345-6789', start: 14, end: 14, inputType: 'deleteSoftLineBackward' }, { text: '', caret: 0 })).toEqual({ text: '(11) 2345-6789', start: 0, end: 14, replacement: '', action: 'cut' });
    expect(fieldEdit({ text: '(11) 2345-6789', start: 14, end: 14, inputType: 'deleteWordBackward' }, { text: '(11) 2345-', caret: 10 })).toMatchObject({ start: 10, end: 14, action: 'cut' });
  });

  it('a change that does not fit the selection keeps the text the browser shows', () => {
    const edit = fieldEdit({ text: '(11) 2345-6789', start: 3, end: 3, inputType: 'insertReplacementText' }, { text: '+33612345678', caret: 12 });
    expect(edit).toEqual(wholeEdit({ text: '+33612345678', caret: 12 }));
  });
});

describe('confirmEdit', () => {
  const show = (edit: FieldEdit, country: string): string => engine.edit({ ...confirmEdit(edit), country, chosen: true }).text;

  it('keeps the plus of a complete number, so the confirmation carries its own country', () => {
    const before = { text: '', start: 0, end: 0, inputType: 'insertFromPaste' };
    const foreign = show(fieldEdit(before, { text: '+33612345678', caret: 12 }), 'BR');
    expect(foreign).toBe('+33 6 12 34 56 78');
    expect(show(wholeEdit({ text: '+33612345678', caret: 12 }), 'BR')).toBe(foreign);
    expect(engine.same('06 12 34 56 78', 'FR', foreign, 'BR', 'client')).toBe('same');
  });

  it('formats a national number in the country of the first field', () => {
    expect(show(wholeEdit({ text: '11912345678', caret: 11 }), 'BR')).toBe('(11) 91234-5678');
  });
});

describe('FieldHistory', () => {
  const moment = (text: string): FieldMoment => ({ entry: { text, country: 'BR', chosen: false }, start: text.length, end: text.length });

  it('gives back each text as it was, both ways', () => {
    const history = new FieldHistory();
    expect(history.undo(moment('x'))).toBeNull();
    history.record(moment(''));
    history.record(moment('1'));
    expect(history.undo(moment('(11)'))).toEqual(moment('1'));
    expect(history.undo(moment('1'))).toEqual(moment(''));
    expect(history.redo(moment(''))).toEqual(moment('1'));
    expect(history.redo(moment('1'))).toEqual(moment('(11)'));
    expect(history.redo(moment('(11)'))).toBeNull();
  });

  it('forgets the redo after a new change, and stays bounded', () => {
    const history = new FieldHistory();
    for (let n = 0; n < 500; n += 1) history.record(moment(String(n)));
    history.undo(moment('500'));
    history.record(moment('new'));
    expect(history.redo(moment('x'))).toBeNull();
    let steps = 0;
    while (history.undo(moment('x')) !== null) steps += 1;
    expect(steps).toBeLessThanOrEqual(100);
  });
});
