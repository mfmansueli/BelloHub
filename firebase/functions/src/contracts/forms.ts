// FORMS-B (docs/plans/forms-link-contract.md section 4): one version of one of her own forms as the client's page gets
// it, the JSON of the app's `PublicForm`. Strict at EVERY level: the page only answers, and points, indicators, ranges
// and results are seen only by her (D121), so a request that carries `values`, `indicators`, `ranges` or anything
// else the page has no use for is refused instead of being stored and served.

import { z } from 'zod';

import { FORM } from '../config/limits.js';
import { looseText, text } from './common.js';

/**
 * A UUID in either case: Swift writes upper case, a page may write lower case. Kept exactly as sent (unlike `Uuid`),
 * because the sealed answers quote these ids back to the app and the page recognises the fixed yes/no ids.
 */
export const FormUuid = z.string().regex(/^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/);

/** `FormOption.yesID` / `noID`: a yes/no question carries exactly these, with empty text (the page says Yes/No). */
export const YES_OPTION_ID = 'F0F00000-0000-4000-8000-000000000001';
export const NO_OPTION_ID = 'F0F00000-0000-4000-8000-000000000002';

export const FORM_QUESTION_KINDS = ['text', 'single', 'multiple', 'number', 'yesNo'] as const;

const PublicFormOptionSchema = z.strictObject({ id: FormUuid, text: looseText(FORM.optionChars) });

const sameId = (left: string, right: string): boolean => left.toUpperCase() === right.toUpperCase();

const PublicFormQuestionSchema = z
  .strictObject({
    id: FormUuid,
    text: text(FORM.questionChars, true),
    kind: z.enum(FORM_QUESTION_KINDS),
    isRequired: z.boolean(),
    options: z.array(PublicFormOptionSchema).max(FORM.options)
  })
  .superRefine((question, ctx) => {
    const { options } = question;
    const issue = (message: string) => {
      ctx.addIssue({ code: 'custom', message, path: ['options'] });
    };
    if (new Set(options.map((option) => option.id.toUpperCase())).size !== options.length) issue('duplicate option id');
    switch (question.kind) {
      case 'text':
      case 'number':
        if (options.length > 0) issue('a text or number question has no options');
        break;
      case 'yesNo': {
        const fixed = options.length === 2 && sameId(options[0]?.id ?? '', YES_OPTION_ID) && sameId(options[1]?.id ?? '', NO_OPTION_ID);
        if (!fixed || options.some((option) => option.text !== '')) issue('a yes/no question carries the fixed ids with empty text');
        break;
      }
      case 'single':
      case 'multiple':
        if (options.length < 2 || options.some((option) => option.text === '')) issue('a choice needs two or more worded options');
        break;
    }
  });

export const PublicFormSchema = z
  .strictObject({
    formID: FormUuid,
    version: z.number().int().min(1).max(100_000),
    title: text(FORM.titleChars),
    details: looseText(FORM.detailsChars, true),
    questions: z.array(PublicFormQuestionSchema).min(1).max(FORM.questions)
  })
  .superRefine((form, ctx) => {
    if (new Set(form.questions.map((question) => question.id.toUpperCase())).size !== form.questions.length) {
      ctx.addIssue({ code: 'custom', message: 'duplicate question id', path: ['questions'] });
    }
  });

export type PublicFormWire = z.output<typeof PublicFormSchema>;
