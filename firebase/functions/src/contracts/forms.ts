// FORMS-B (docs/plans/forms-link-contract.md section 4): one version of one of her own forms as the client's page gets
// it, the JSON of the app's `PublicForm`. Strict at EVERY level: the page only answers, and points, indicators, ranges
// and results are seen only by her (D121), so a request that carries `values`, `indicators`, `ranges` or anything
// else the page has no use for is refused instead of being stored and served.

import { z } from 'zod';

import { CONSENT, FORM, REQUEST } from '../config/limits.js';
import { sha256Hex } from '../lib/crypto.js';
import { looseText, text } from './common.js';

/**
 * A UUID in either case: Swift writes upper case, a page may write lower case. Kept exactly as sent (unlike `Uuid`),
 * because the sealed answers quote these ids back to the app and the page recognises the fixed yes/no ids.
 */
export const FormUuid = z.string().regex(/^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/);

/** `FormOption.yesID` / `noID`: a yes/no question carries exactly these, with empty text (the page says Yes/No). */
export const YES_OPTION_ID = 'F0F00000-0000-4000-8000-000000000001';
export const NO_OPTION_ID = 'F0F00000-0000-4000-8000-000000000002';

/** D188: `photo` and `file` ask the client to send photos or files (each in its own sealed envelope); never options. */
export const FORM_QUESTION_KINDS = ['text', 'single', 'multiple', 'number', 'yesNo', 'photo', 'file'] as const;

/** The app's photo purposes (D189: no fourth). A photo lands in the visit with it. */
export const PHOTO_PURPOSES = ['before', 'progress', 'after'] as const;

/** Swift `FormPhotoRequest`: what a photo request asks for, besides its words (the question's text). */
const PhotoRequestSchema = z.strictObject({
  purpose: z.enum(PHOTO_PURPOSES),
  count: z.number().int().min(1).max(REQUEST.photoCount),
  showsTips: z.boolean(),
  /** D199: how to take the photos ("From the front and from each side, in daylight"), shown under the title. */
  details: looseText(REQUEST.photoDetailsChars, true).optional()
});

/** Swift `FormFileRequest`. */
const FileRequestSchema = z.strictObject({ count: z.number().int().min(1).max(REQUEST.fileCount) });

const PublicFormOptionSchema = z.strictObject({ id: FormUuid, text: looseText(FORM.optionChars) });

const sameId = (left: string, right: string): boolean => left.toUpperCase() === right.toUpperCase();

const PublicFormQuestionSchema = z
  .strictObject({
    id: FormUuid,
    text: text(FORM.questionChars, true),
    kind: z.enum(FORM_QUESTION_KINDS),
    isRequired: z.boolean(),
    options: z.array(PublicFormOptionSchema).max(FORM.options),
    photo: PhotoRequestSchema.optional(),
    file: FileRequestSchema.optional()
  })
  .superRefine((question, ctx) => {
    const { options } = question;
    const issue = (message: string) => {
      ctx.addIssue({ code: 'custom', message, path: ['options'] });
    };
    if (new Set(options.map((option) => option.id.toUpperCase())).size !== options.length) issue('duplicate option id');
    // A request rides only on its own kind: a photo question carries `photo`, a file question `file`, nothing else does.
    if ((question.photo !== undefined) !== (question.kind === 'photo')) {
      ctx.addIssue({ code: 'custom', message: 'a photo request rides only on a photo question', path: ['photo'] });
    }
    if ((question.file !== undefined) !== (question.kind === 'file')) {
      ctx.addIssue({ code: 'custom', message: 'a file request rides only on a file question', path: ['file'] });
    }
    switch (question.kind) {
      case 'text':
      case 'number':
      case 'photo':
      case 'file':
        if (options.length > 0) issue('a text, number, photo or file question has no options');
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
    const slots = requestSlots(form);
    if (slots.photos + slots.files > REQUEST.itemsPerForm) {
      ctx.addIssue({ code: 'custom', message: `at most ${String(REQUEST.itemsPerForm)} photos and files per form`, path: ['questions'] });
    }
  });

export type PublicFormWire = z.output<typeof PublicFormSchema>;

/**
 * SEC-09 (D188): how many photo and file envelopes a link to this form accepts: what its requests ask for, no more.
 * Pure; also what `createFormLink` stores on the link.
 */
export function requestSlots(form: Pick<PublicFormWire, 'questions'>): { photos: number; files: number } {
  let photos = 0;
  let files = 0;
  for (const question of form.questions) {
    if (question.kind === 'photo') photos += question.photo?.count ?? 0;
    if (question.kind === 'file') files += question.file?.count ?? 0;
  }
  return { photos, files };
}

/** SHA-256 hex of a text's exact UTF-8 bytes: the Swift `ConsentTextHash.hash`. Never normalized here. */
export function consentTextHash(text: string): string {
  return sha256Hex(text);
}

/**
 * D188 (G): a consent by link as the client's page gets it, the JSON of the app's `PublicConsent`: her title, her
 * words (copied as they are, up to `CONSENT.textChars`), the version and the hash of those words, and whether a selfie
 * is asked (D191). The hash must be the SHA-256 of the exact text sent, so a page and an app can never disagree on
 * which words were signed. Strict: nothing else of her form travels.
 */
export const PublicConsentSchema = z
  .strictObject({
    consentID: FormUuid,
    version: z.number().int().min(1).max(100_000),
    title: text(FORM.titleChars),
    // Her words as they are: never cleaned or reflowed here, or the hash would no longer match.
    text: z.string().min(1).max(CONSENT.textChars),
    textHash: z.string().regex(/^[0-9a-f]{64}$/),
    asksSelfie: z.boolean()
  })
  .superRefine((consent, ctx) => {
    if (consentTextHash(consent.text) !== consent.textHash) {
      ctx.addIssue({ code: 'custom', message: 'the hash is not the hash of the text', path: ['textHash'] });
    }
  });

export type PublicConsentWire = z.output<typeof PublicConsentSchema>;
