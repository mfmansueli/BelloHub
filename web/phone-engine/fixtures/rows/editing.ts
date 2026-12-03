// P5.7: the caret follows the digits, nothing is lost, and the country only changes when the text is sure of it.
import type { EditingCase } from '../types';
import { edits } from './make';

const digits: EditingCase[] = [
  edits('type-first', 'insert', '|', '1|', { replacement: '1' }),
  edits('type-second', 'insert', '1|', '(11)|', { replacement: '1' }),
  edits('type-third', 'insert', '(11)|', '(11) 9|', { replacement: '9' }),
  edits('type-last', 'insert', '(11) 96123-456|', '(11) 96123-4567|', { replacement: '7' }),
  edits('type-one-too-many', 'insert', '(11) 96123-4567|', '119612345678|', { replacement: '8' }),
  edits('type-in-the-middle', 'insert', '(11) 9|234-5678', '(11) 91|234-5678', { replacement: '1' }),
  edits('type-in-the-middle-fixed', 'insert', '(11) 23|5-6789', '(11) 234|5-6789', { replacement: '4' }),
  edits('type-at-the-start', 'insert', '|(11) 2345-6789', '0|1123456789', { replacement: '0' }),
  edits('type-several', 'insert', '(11)|', '(11) 96123-4567|', { replacement: '961234567' }),
  edits('type-a-separator', 'insert', '(11)|', '(11)|', { replacement: '-' }),
  edits('type-a-space', 'insert', '(11) 9|', '(11) 9|', { replacement: ' ' }),
  edits('type-no-country', 'insert', '1|', '11|', { replacement: '1', country: null }),
  edits('type-unknown-country', 'insert', '1|', '11|', { replacement: '1', country: 'ZZ', countryAfter: null }),
  edits('type-arabic-indic', 'insert', '(11) 9|', '(11) 91|', { replacement: '١' }),
  edits('type-arabic-indic-sa', 'insert', '051|', '051 2|', { replacement: '٢', country: 'SA' }),
  edits('type-persian', 'insert', '(11) 9|', '(11) 91|', { replacement: '۱' }),
  edits('type-devanagari', 'insert', '81234|', '81234 5|', { replacement: '५', country: 'IN' }),
  edits('type-fullwidth', 'insert', '(11) 9|', '(11) 91|', { replacement: '１' }),
  edits('type-a-letter', 'insert', '(11) 9|', '(11) 9a|', { replacement: 'a' }),
  edits('type-after-a-letter', 'insert', '(11) 9a|', '(11) 9a1|', { replacement: '1' }),
  edits('type-a-slash-late', 'insert', '030 1234|', '030 1234/|', { replacement: '/', country: 'DE' }),
];

const removing: EditingCase[] = [
  edits('backspace-digit', 'backspace', '(11) 96123-4567|', '(11) 96123-456|'),
  edits('backspace-at-separator', 'backspace', '(11) 2345-|6789', '(11) 234|6-789'),
  edits('backspace-after-parenthesis', 'backspace', '(11)|', '1|'),
  edits('backspace-at-the-start', 'backspace', '|(11) 9', '|(11) 9'),
  edits('backspace-after-the-open-parenthesis', 'backspace', '(|11) 2345-6789', '|(11) 2345-6789'),
  edits('backspace-last-digit', 'backspace', '1|', '|'),
  edits('backspace-letter', 'backspace', '(11) 9a|', '(11) 9|'),
  edits('backspace-emoji', 'backspace', '(11) 9😀|', '(11) 9|'),
  edits('backspace-too-long', 'backspace', '119612345678|', '(11) 96123-4567|'),
  edits('delete-forward-digit', 'deleteForward', '(11) |2345-6789', '(11|) 3456-789'),
  edits('delete-forward-at-separator', 'deleteForward', '(11) 2345|-6789', '(11) 2345|-789'),
  edits('delete-forward-at-the-start', 'deleteForward', '|(11) 2345-6789', '|(12) 3456-789'),
  edits('delete-forward-at-the-end', 'deleteForward', '(11) 9|', '(11) 9|'),
  edits('selection-backspace', 'backspace', '(11) |2345-67|29', '(11|) 29'),
  edits('selection-delete-forward', 'deleteForward', '(11) |2345-67|29', '(11|) 29'),
  edits('selection-typed-over', 'insert', '(11) |2345|-6789', '(11) 3|678-9', { replacement: '3' }),
  edits('selection-replaced', 'insert', '(11) |2345|-6789', '(11) 3123|-6789', { replacement: '3123' }),
  edits('selection-cut', 'cut', '(11) |2345|-2789', '(11|) 2789'),
  edits('clear-backspace', 'backspace', '|(11) 2345-6789|', '|'),
  edits('clear-cut', 'cut', '|(11) 2345-6789|', '|'),
  edits('cut-nothing', 'cut', '(11) 2|345', '(11) 2|345'),
];

const FRENCH = { country: 'BR', countryAfter: 'FR', chosenAfter: true } as const;

const pasting: EditingCase[] = [
  edits('paste-national', 'paste', '|', '(11) 2345-6789|', { replacement: '11 2345 6789' }),
  edits('paste-national-part', 'paste', '(11)|', '(11) 2345-6789|', { replacement: '2345-6789' }),
  edits('paste-in-the-middle', 'paste', '(11) 2|89', '(11) 2345-67|89', { replacement: '34567' }),
  edits('paste-devanagari', 'paste', '|', '081234 56789|', { replacement: '०८१२३४५६७८९', country: 'IN' }),
  edits('paste-arabic-indic', 'paste', '|', '051 234 5678|', { replacement: '٠٥١٢٣٤٥٦٧٨', country: 'SA' }),
  edits('paste-plus-foreign', 'paste', '|', '06 12 34 56 78|', { replacement: '+33 6 12 34 56 78', ...FRENCH }),
  edits('paste-plus-foreign-chosen', 'paste', '|', '06 12 34 56 78|', { replacement: '+33612345678', ...FRENCH, chosen: true }),
  edits('paste-plus-fullwidth', 'paste', '|', '06 12 34 56 78|', { replacement: '＋33612345678', ...FRENCH }),
  edits('paste-plus-isolates', 'paste', '|', '06 12 34 56 78|', { replacement: '\u{2066}+33 6 12 34 56 78\u{2069}', ...FRENCH }),
  edits('paste-tel', 'paste', '|', '06 12 34 56 78|', { replacement: 'tel:+33-6-12-34-56-78', ...FRENCH }),
  edits('paste-plus-over-a-number', 'paste', '|(11) 2345-6789|', '06 12 34 56 78|', { replacement: '+33612345678', ...FRENCH }),
  edits('paste-plus-own', 'paste', '|', '(11) 96123-4567|', { replacement: '+55 11 96123-4567', chosenAfter: true }),
  edits('paste-plus-unfinished', 'paste', '|', '+33 6 12|', { replacement: '+33612', ...FRENCH, isInternational: true }),
  edits('paste-plus-no-country', 'paste', '|', '06 12 34 56 78|', { replacement: '+33612345678', country: null, countryAfter: 'FR', chosenAfter: true }),
  edits('paste-plus-unknown-code', 'paste', '|', '+99912345678|', { replacement: '+99912345678', isInternational: true }),
  edits('paste-shared-ca-chosen', 'paste', '|', '(201) 555-0123|', { replacement: '+12015550123', country: 'CA', chosen: true }),
  edits('paste-shared-us-suggested', 'paste', '|', '(506) 234-5678|', { replacement: '+15062345678', country: 'US', countryAfter: 'CA', chosenAfter: true }),
  edits('paste-shared-sure', 'paste', '|', '(506) 234-5678|', { replacement: '+15062345678', countryAfter: 'CA', chosenAfter: true }),
  edits('paste-shared-not-sure', 'paste', '|', '+39 312 345 6789|', { replacement: '+393123456789', countryAfter: null, isInternational: true }),
  edits('paste-shared-it-suggested', 'paste', '|', '312 345 6789|', { replacement: '+393123456789', country: 'IT', chosenAfter: true }),
  edits('paste-extension', 'paste', '|', '(11) 3123-4567 ramal 9|', { replacement: '(11) 3123-4567 ramal 9' }),
  edits('paste-two-numbers', 'paste', '|', '(11) 91234-5678/79|', { replacement: '(11) 91234-5678/79' }),
  edits('paste-words', 'paste', '|', 'Anna +33 6 12 34 56 78|', { replacement: 'Anna +33 6 12 34 56 78' }),
  edits('paste-plus-in-the-middle', 'paste', '(11) 9|', '(11) 9+33612345678|', { replacement: '+33612345678' }),
  edits('paste-65-units', 'paste', '|', '9'.repeat(65) + '|', { replacement: '9'.repeat(65) }),
  edits('autofill-plus', 'autofill', '|', '(11) 96123-4567|', { replacement: '+5511961234567', chosenAfter: true }),
  edits('autofill-own-code', 'autofill', '|', '(11) 96123-4567|', { replacement: '5511961234567', chosenAfter: true }),
  edits('autofill-own-code-gb', 'autofill', '|', '07400 123456|', { replacement: '447400123456', country: 'GB', chosenAfter: true }),
  edits('autofill-national', 'autofill', '|(11) 2|', '(11) 96123-4567|', { replacement: '11961234567' }),
];

const PLUS = { isInternational: true } as const;

const international: EditingCase[] = [
  edits('plus-typed', 'insert', '|', '+|', { replacement: '+', ...PLUS }),
  edits('plus-fullwidth-typed', 'insert', '|', '+|', { replacement: '＋', ...PLUS }),
  edits('plus-code-unfinished', 'insert', '+|', '+5|', { replacement: '5', ...PLUS }),
  edits('plus-code-one-country', 'insert', '+3|', '+33|', { replacement: '3', ...PLUS, countryAfter: 'FR', chosenAfter: true }),
  edits('plus-code-own', 'insert', '+5|', '+55|', { replacement: '5', ...PLUS }),
  edits('plus-code-shared', 'insert', '+4|', '+44|', { replacement: '4', ...PLUS, countryAfter: null }),
  edits('plus-code-shared-was-chosen', 'insert', '+4|', '+44|', { replacement: '4', ...PLUS, chosen: true, countryAfter: null, chosenAfter: false }),
  edits('plus-1-nothing-chosen', 'insert', '+|', '+1|', { replacement: '1', ...PLUS, countryAfter: null }),
  edits('plus-1-ca-chosen', 'insert', '+|', '+1|', { replacement: '1', ...PLUS, country: 'CA', chosen: true }),
  edits('plus-1-us-suggested', 'insert', '+|', '+1|', { replacement: '1', ...PLUS, country: 'US' }),
  edits('plus-unknown-code', 'insert', '+99|', '+999|', { replacement: '9', ...PLUS }),
  edits('plus-shared-becomes-sure', 'insert', '+44 7400 12345|', '+44 7400 123456|', { replacement: '6', ...PLUS, country: null, countryAfter: 'GB', chosenAfter: true }),
  edits('plus-complete-stays-while-typing', 'insert', '+33 6 12 34 56 7|', '+33 6 12 34 56 78|', { replacement: '8', ...PLUS, country: 'FR', chosen: true }),
  edits('plus-code-back-to-unfinished', 'backspace', '+33|', '+3|', { ...PLUS, country: 'FR', chosen: true }),
  edits('plus-shared-back-to-unfinished', 'backspace', '+44|', '+4|', { ...PLUS, country: null }),
  edits('plus-removed', 'backspace', '+|33 6 12', '|3 36 12', { country: 'FR', chosen: true }),
  edits('plus-backspace-at-separator', 'backspace', '+33 |6 12', '+3|6 1 2', { ...PLUS, country: 'FR', chosen: true, countryAfter: 'HU' }),
  edits('plus-middle', 'insert', '+33 6 |2', '+33 6 1|2', { replacement: '1', ...PLUS, country: 'FR', chosen: true }),
];

const PT_FRENCH = { country: 'PT', countryAfter: 'FR', chosenAfter: true } as const;

// The control shows the country of the number that will be saved, also when its code came after 00 or 011.
const prefixed: EditingCase[] = [
  edits('idd-typed-unfinished', 'insert', '00336123456|', '00 3361234567|', { replacement: '7', country: 'PT' }),
  edits('idd-typed-complete', 'insert', '003361234567|', '+33 6 12 34 56 78|', { replacement: '8', ...PT_FRENCH, ...PLUS }),
  edits('idd-typed-complete-chosen', 'insert', '003361234567|', '+33 6 12 34 56 78|', { replacement: '8', ...PT_FRENCH, chosen: true, ...PLUS }),
  edits('idd-typed-in-the-middle', 'insert', '00336|2345678', '+33 6 1|2 34 56 78', { replacement: '1', ...PT_FRENCH, ...PLUS }),
  edits('idd-typed-us', 'insert', '0113361234567|', '+33 6 12 34 56 78|', { replacement: '8', ...PT_FRENCH, country: 'US', ...PLUS }),
  edits('idd-typed-arabic-indic', 'insert', '٠٠٣٣٦١٢٣٤٥٦٧|', '+33 6 12 34 56 78|', { replacement: '٨', ...PT_FRENCH, ...PLUS }),
  edits('idd-typed-own-code', 'insert', '0035191234567|', '00 351 912 345 678|', { replacement: '8', country: 'PT' }),
  edits('idd-typed-shared', 'insert', '0039312345678|', '+39 312 345 6789|', { replacement: '9', country: 'PT', countryAfter: null, ...PLUS }),
  edits('idd-pasted', 'paste', '|', '06 12 34 56 78|', { replacement: '0033 6 12 34 56 78', ...PT_FRENCH }),
  edits('idd-pasted-with-zero', 'paste', '|', '06 12 34 56 78|', { replacement: '0033 (0)6 12 34 56 78', ...PT_FRENCH }),
  edits('idd-autofilled', 'autofill', '|', '06 12 34 56 78|', { replacement: '0033612345678', ...PT_FRENCH }),
  edits('idd-country-change', 'insert', '0033612345678|', '+33 6 12 34 56 78|', { ...PT_FRENCH, chosen: true, ...PLUS }),
  edits('idd-br-is-not-guessed', 'paste', '|', '0033612345678|', { replacement: '0033612345678' }),
];

// A shared code leaves no country; the suggestion comes back when its plus is gone.
const suggestion: EditingCase[] = [
  edits('suggested-after-plus-1', 'backspace', '+1|', '+|', { country: null, suggested: 'BR', ...PLUS }),
  edits('suggested-after-plus', 'backspace', '+|', '|', { country: null, suggested: 'BR', countryAfter: 'BR' }),
  edits('suggested-after-clear', 'cut', '|+44 7700 900123|', '|', { country: null, suggested: 'BR', countryAfter: 'BR' }),
  edits('suggested-after-the-plus-only', 'backspace', '+|1 1', '|(11)', { country: null, suggested: 'BR', countryAfter: 'BR' }),
  edits('suggested-typed', 'insert', '(11)|', '(11) 9|', { replacement: '9', country: null, suggested: 'BR', countryAfter: 'BR' }),
  edits('suggested-typed-over', 'insert', '|+44 7700 900123|', '1|', { replacement: '1', country: null, suggested: 'BR', countryAfter: 'BR' }),
  edits('suggested-unreadable', 'insert', '1|', '1a|', { replacement: 'a', country: null, suggested: 'BR', countryAfter: 'BR' }),
  edits('suggested-unknown', 'backspace', '+|', '|', { country: null, suggested: 'ZZ' }),
  edits('suggested-never-replaces', 'backspace', '+|', '|', { country: 'FR', chosen: true, suggested: 'BR' }),
];

const whole: EditingCase[] = [
  edits('country-change-keeps-digits', 'replaceAll', '|', '912 34 56 78|', { replacement: '912 345 678|', country: 'ES', chosen: true }),
  edits('country-change-long', 'replaceAll', '|', '0612345678|', { replacement: '06 12 34 56 78|', country: 'BR', chosen: true }),
  edits('country-change-with-plus', 'replaceAll', '|', '06 12 34 56 78|', { replacement: '+33 6 12 34 56 78|', chosen: true, countryAfter: 'FR' }),
  edits('country-change-caret', 'replaceAll', '|', '912 3|4 56 78', { replacement: '912 3|45 678', country: 'ES', chosen: true }),
  edits('composition-ends', 'replaceAll', '|', '(11) 96123-4567|', { replacement: '１１９６１２３４５６７|' }),
  edits('first-display', 'replaceAll', '|', '(11) 96123-4567|', { replacement: '+5511961234567|', chosenAfter: true }),
  edits('clear-all', 'replaceAll', '|', '|', { replacement: '|' }),
];

// Undo: the field puts back the old text and caret itself and never asks the engine, so the only thing to prove is that
// the same edit on the same state gives the same answer again.
const undo: EditingCase[] = [
  edits('undo-then-again', 'insert', '(11) 9|', '(11) 91|', { replacement: '1' }),
  edits('undo-paste-then-again', 'paste', '(11) 9|', '(11) 91234-5678|', { replacement: '12345678' }),
];

export const editingRows: readonly EditingCase[] = [...digits, ...removing, ...pasting, ...international, ...prefixed, ...suggestion, ...whole, ...undo];
