// Form import fidelity (docs/plans/form-import-fidelity-2026-12.md) on the client's page: her imported form keeps its
// sections (C1), its text inputs and choice details (C3), what each photo shows (C4) and its signature step (C5), and
// the sealed `form` payload carries details and the signature with the hash of the words signed, as the app checks.

import { describe, expect, it } from 'vitest';

import { parsePublicForm } from '../../src/api/parse';
import type { PublicForm, PublicFormQuestion } from '../../src/api/types';
import {
  buildFormPayload,
  detailsKey,
  firstProblem,
  headingsOf,
  minutesFor,
  signatureProblem,
  stepQuestions,
  textHashOf,
} from '../../src/routes/form/customForm';
import { photoRequestOf } from '../../src/routes/form/requests/formRequests';

function makeForm(): PublicForm {
  return parsePublicForm({
    formID: 'F', version: 2, title: 'Acne', details: 'Answer what applies to you.',
    questions: [
      { id: 's1', text: 'A. History', kind: 'section', isRequired: true, options: [], section: { level: 1 } },
      { id: 'q1', text: 'Your phone', kind: 'text', isRequired: false, options: [], input: 'phone' },
      { id: 's2', text: 'Treatments', kind: 'section', isRequired: false, options: [], section: { level: 2 } },
      { id: 'q2', text: 'Family acne?', kind: 'single', isRequired: false, options: [{ id: 'y', text: 'Yes' }, { id: 'n', text: 'No' }], asksDetails: true },
      { id: 'q3', text: 'Photos', kind: 'photo', isRequired: false, options: [], photo: { purpose: 'before', count: 3, showsTips: false, labels: ['From the front', 'Left side', 'Right side', 'Extra'] } },
      { id: 's3', text: 'B. Consent', kind: 'section', isRequired: false, options: [] },
      { id: 'q4', text: 'I declare that the information above is true.', kind: 'signature', isRequired: true, options: [] },
      { id: 'q5', text: 'A newer kind', kind: 'drawing', isRequired: false, options: [] },
    ],
  });
}

function question(form: PublicForm, id: string): PublicFormQuestion {
  const found = form.questions.find((item) => item.id === id);
  if (found === undefined) throw new Error(id);
  return found;
}

describe('form import fidelity on the page', () => {
  it('reads sections, inputs, details, photo labels and the signature; a kind it does not know is left out', () => {
    const form = makeForm();
    expect(form.questions.map((item) => item.kind)).toEqual(['section', 'text', 'section', 'single', 'photo', 'section', 'signature']);
    expect(question(form, 's1').isRequired).toBe(false);
    expect(question(form, 's2').section).toEqual({ level: 2 });
    expect(question(form, 's3').section).toEqual({ level: 1 });
    expect(question(form, 'q1').input).toBe('phone');
    expect(question(form, 'q2').asksDetails).toBe(true);
    // One label per photo at most.
    expect(photoRequestOf(question(form, 'q3')).labels).toEqual(['From the front', 'Left side', 'Right side']);
  });

  it('steps go through the questions only, each under its section and subsection', () => {
    const form = makeForm();
    expect(stepQuestions(form).questions.map((item) => item.id)).toEqual(['q1', 'q2', 'q3', 'q4']);
    expect(headingsOf(form, 'q1')).toEqual({ section: 'A. History' });
    expect(headingsOf(form, 'q2')).toEqual({ section: 'A. History', subsection: 'Treatments' });
    expect(headingsOf(form, 'q4')).toEqual({ section: 'B. Consent' });
    // A heading costs no time; signing does.
    expect(minutesFor(form)).toBe(minutesFor(stepQuestions(form)));
  });

  it('the words signed hash as the app checks them: SHA-256 of the UTF-8 bytes, lowercase hex', async () => {
    expect(await textHashOf('abc')).toBe('ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
    expect(await textHashOf('Declaração')).toHaveLength(64);
  });

  it('a required signature stops the send until there is a name and a drawing', () => {
    const form = stepQuestions(makeForm());
    const signature = question(form, 'q4');
    expect(signatureProblem(signature, undefined)).toBe('signature');
    expect(signatureProblem(signature, { name: ' ', png: 'iVBOR', textHash: 'h' })).toBe('signature');
    expect(signatureProblem(signature, { name: 'Ana', png: 'iVBOR', textHash: 'h' })).toBeNull();
    expect(firstProblem(form, {}, 'en')).toBe(3);
    expect(firstProblem(form, {}, 'en', { q4: { name: 'Ana', png: 'iVBOR', textHash: 'h' } })).toBeNull();
  });

  it('the payload carries a choice with its details, details alone, and the signature; never a heading', async () => {
    const form = stepQuestions(makeForm());
    const textHash = await textHashOf(question(form, 'q4').text);
    const payload = buildFormPayload(
      form,
      { q1: '+55 11 99999-0000', q2: ['y'], [detailsKey('q2')]: '  my mother, as a teen  ' },
      { linkId: 'L', localeId: 'en', now: new Date('2026-12-07T10:00:00Z'), signatures: { q4: { name: ' Ana Lima ', png: 'iVBOR', textHash } } },
    );
    expect(payload.answers).toEqual([
      { questionID: 'q1', value: { text: '+55 11 99999-0000' } },
      { questionID: 'q2', value: { choices: ['y'] }, details: 'my mother, as a teen' },
      { questionID: 'q4', value: { signature: { name: 'Ana Lima', png: 'iVBOR', textHash } } },
    ]);
    const detailsOnly = buildFormPayload(form, { [detailsKey('q2')]: 'not sure' }, { linkId: 'L', localeId: 'en', now: new Date() });
    expect(detailsOnly.answers).toEqual([{ questionID: 'q2', value: { choices: [] }, details: 'not sure' }]);
  });
});
