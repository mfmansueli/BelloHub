// FORMS-B (docs/plans/forms-link-contract.md section 4): one version of one of her own forms as the client's page gets
// it, the JSON of the app's `PublicForm`. Strict at EVERY level: the page only answers, and points, indicators, ranges
// and results are seen only by her (D121), so a request that carries `values`, `indicators`, `ranges` or anything
// else the page has no use for is refused instead of being stored and served.

import { z } from 'zod';

import { CONSENT, FORM, PREFILL, REQUEST } from '../config/limits.js';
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

/**
 * D188: `photo` and `file` ask the client to send photos or files (each in its own sealed envelope); never options.
 * Form import fidelity (2026-12, C1 and C5): `section` is a heading of her document (never answered, never counted as a
 * question) and `signature` is a step where the client signs the words of the question, drawn on the page and sealed
 * inside the form's answer.
 */
export const FORM_QUESTION_KINDS = ['text', 'single', 'multiple', 'number', 'yesNo', 'photo', 'file', 'section', 'signature'] as const;

/** C3: how a text answer is typed. Absent is one line of text. */
export const TEXT_INPUTS = ['long', 'date', 'phone', 'email'] as const;

/** The app's photo purposes (D189: no fourth). A photo lands in the visit with it. */
export const PHOTO_PURPOSES = ['before', 'progress', 'after'] as const;

/** Swift `FormPhotoRequest`: what a photo request asks for, besides its words (the question's text). */
const PhotoRequestSchema = z
  .strictObject({
    purpose: z.enum(PHOTO_PURPOSES),
    count: z.number().int().min(1).max(REQUEST.photoCount),
    showsTips: z.boolean(),
    /** D199: how to take the photos ("From the front and from each side, in daylight"), shown under the title. */
    details: looseText(REQUEST.photoDetailsChars, true).optional(),
    /** C4: what each photo shows ("Front", "Left side"), from her document; at most one per photo. */
    labels: z.array(text(REQUEST.photoLabelChars)).max(REQUEST.photoCount).optional()
  })
  .superRefine((photo, ctx) => {
    if (photo.labels !== undefined && photo.labels.length > photo.count) {
      ctx.addIssue({ code: 'custom', message: 'at most one label per photo', path: ['labels'] });
    }
  });

/** Swift `FormFileRequest`. */
const FileRequestSchema = z.strictObject({ count: z.number().int().min(1).max(REQUEST.fileCount) });

/** Swift `FormSectionHeading`: a section (1) or a subsection (2) of her document. */
const SectionSchema = z.strictObject({ level: z.union([z.literal(1), z.literal(2)]) });

const PublicFormOptionSchema = z.strictObject({ id: FormUuid, text: looseText(FORM.optionChars) });

const sameId = (left: string, right: string): boolean => left.toUpperCase() === right.toUpperCase();

const PublicFormQuestionSchema = z
  .strictObject({
    id: FormUuid,
    // A signature's words may be a long declaration; the cap of every other kind is checked below.
    text: text(FORM.signatureTextChars, true),
    kind: z.enum(FORM_QUESTION_KINDS),
    isRequired: z.boolean(),
    options: z.array(PublicFormOptionSchema).max(FORM.options),
    photo: PhotoRequestSchema.optional(),
    file: FileRequestSchema.optional(),
    section: SectionSchema.optional(),
    /** C3: only on a text question. */
    input: z.enum(TEXT_INPUTS).optional(),
    /** C3: a choice question that also takes an optional "details" text. */
    asksDetails: z.boolean().optional()
  })
  .superRefine((question, ctx) => {
    const { options } = question;
    const issue = (message: string) => {
      ctx.addIssue({ code: 'custom', message, path: ['options'] });
    };
    const ridesOnly = (present: boolean, kinds: readonly string[], field: string) => {
      if (present !== kinds.includes(question.kind)) {
        ctx.addIssue({ code: 'custom', message: `${field} rides only on ${kinds.join(' or ')}`, path: [field] });
      }
    };
    if (new Set(options.map((option) => option.id.toUpperCase())).size !== options.length) issue('duplicate option id');
    // A request rides only on its own kind: a photo question carries `photo`, a file question `file`, nothing else does.
    ridesOnly(question.photo !== undefined, ['photo'], 'photo');
    ridesOnly(question.file !== undefined, ['file'], 'file');
    ridesOnly(question.section !== undefined, ['section'], 'section');
    if (question.input !== undefined && question.kind !== 'text') {
      ctx.addIssue({ code: 'custom', message: 'input rides only on text', path: ['input'] });
    }
    if (question.asksDetails === true && !['single', 'multiple', 'yesNo'].includes(question.kind)) {
      ctx.addIssue({ code: 'custom', message: 'details ride only on a choice', path: ['asksDetails'] });
    }
    if (question.kind !== 'signature' && question.text.length > FORM.questionChars) {
      ctx.addIssue({ code: 'custom', message: 'question too long', path: ['text'] });
    }
    switch (question.kind) {
      case 'text':
      case 'number':
      case 'photo':
      case 'file':
      case 'section':
      case 'signature':
        if (options.length > 0) issue('a text, number, photo, file, section or signature question has no options');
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
    if ((question.kind === 'section') && question.isRequired) {
      ctx.addIssue({ code: 'custom', message: 'a section is never required', path: ['isRequired'] });
    }
  });

export const PublicFormSchema = z
  .strictObject({
    formID: FormUuid,
    version: z.number().int().min(1).max(100_000),
    title: text(FORM.titleChars),
    details: looseText(FORM.detailsChars, true),
    questions: z.array(PublicFormQuestionSchema).min(1).max(FORM.questions + FORM.sections)
  })
  .superRefine((form, ctx) => {
    if (new Set(form.questions.map((question) => question.id.toUpperCase())).size !== form.questions.length) {
      ctx.addIssue({ code: 'custom', message: 'duplicate question id', path: ['questions'] });
    }
    const sections = form.questions.filter((question) => question.kind === 'section').length;
    const signatures = form.questions.filter((question) => question.kind === 'signature').length;
    if (sections > FORM.sections) ctx.addIssue({ code: 'custom', message: 'too many sections', path: ['questions'] });
    if (form.questions.length - sections > FORM.questions) ctx.addIssue({ code: 'custom', message: 'too many questions', path: ['questions'] });
    if (form.questions.length === sections) ctx.addIssue({ code: 'custom', message: 'a form needs a question', path: ['questions'] });
    if (signatures > FORM.signatures) ctx.addIssue({ code: 'custom', message: 'too many signatures', path: ['questions'] });
    const slots = requestSlots(form);
    if (slots.photos + slots.files > REQUEST.itemsPerForm) {
      ctx.addIssue({ code: 'custom', message: `at most ${String(REQUEST.itemsPerForm)} photos and files per form`, path: ['questions'] });
    }
    if (Buffer.byteLength(JSON.stringify(form), 'utf8') > FORM.wireBytes) {
      ctx.addIssue({ code: 'custom', message: 'the form is too large', path: ['questions'] });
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

/** A SHA-256 as 64 lowercase hex digits, the only shape a hash takes on the wire. */
export const Sha256Hex = z.string().regex(/^[0-9a-f]{64}$/);

/** D227: one page of her document as the app drew it: the SHA-256 of its JPEG and its size in pixels. */
const ConsentPageSchema = z.strictObject({
  sha256: Sha256Hex,
  width: z.number().int().min(1).max(CONSENT.pageSide),
  height: z.number().int().min(1).max(CONSENT.pageSide)
});

/** D227: her own document, shown to the client as its pages, in order. */
const ConsentDocumentSchema = z.strictObject({
  fileName: text(CONSENT.fileNameChars).optional(),
  pages: z.array(ConsentPageSchema).min(1).max(CONSENT.documentPages)
});

/** What one hash covers (D228): the text, the image-use words and the document's pages. */
export interface SignedConsentParts {
  readonly text: string;
  readonly imageUse?: string | undefined;
  readonly document?: { readonly pages: readonly { readonly sha256: string }[] } | undefined;
}

/** The separator of the parts a consent's hash covers (U+001E, the record separator), the Swift `ConsentTextHash`'s. */
const PART = '\x1e';

/**
 * D228: the hash of everything the client signs, the Swift `ConsentTextHash.signed`. With no image-use words and no
 * document it is the text's own hash (D188, unchanged); otherwise the text, "image-use" and her words, then "page" and
 * each page's SHA-256 in order, joined by U+001E, hashed once.
 */
export function consentContentHash(consent: SignedConsentParts): string {
  const parts = [consent.text];
  if (consent.imageUse !== undefined) parts.push('image-use', consent.imageUse);
  for (const page of consent.document?.pages ?? []) parts.push('page', page.sha256);
  return parts.length === 1 ? consentTextHash(consent.text) : sha256Hex(parts.join(PART));
}

/**
 * D188 (G): a consent by link as the client's page gets it, the JSON of the app's `PublicConsent`: her title, her
 * words (copied as they are, up to `CONSENT.textChars`), the version and the hash of what is signed, and whether a
 * selfie is asked (D191). D227: or her own document (`document.pages`, served one by one by `getConsentPage`), with
 * initials on every page when she asks (`asksInitials`, only with a document), and a separate image-use tick in her
 * own words (`imageUse`). The hash must be `consentContentHash` of what was sent, so a page and an app can never
 * disagree on what was signed. Strict: nothing else of her form travels.
 */
export const PublicConsentSchema = z
  .strictObject({
    consentID: FormUuid,
    version: z.number().int().min(1).max(100_000),
    title: text(FORM.titleChars),
    // Her words as they are: never cleaned or reflowed here, or the hash would no longer match. Empty only beside a
    // document (D227), which is then what she asks the client to read.
    text: z.string().max(CONSENT.textChars),
    textHash: Sha256Hex,
    asksSelfie: z.boolean(),
    imageUse: z.string().min(1).max(CONSENT.imageUseChars).optional(),
    asksInitials: z.boolean().optional(),
    document: ConsentDocumentSchema.optional()
  })
  .superRefine((consent, ctx) => {
    if (consent.text === '' && consent.document === undefined) {
      ctx.addIssue({ code: 'custom', message: 'a consent needs words or a document', path: ['text'] });
    }
    if (consent.asksInitials === true && consent.document === undefined) {
      ctx.addIssue({ code: 'custom', message: 'initials ride only on a document', path: ['asksInitials'] });
    }
    if (consentContentHash(consent) !== consent.textHash) {
      ctx.addIssue({ code: 'custom', message: 'the hash is not the hash of what is signed', path: ['textHash'] });
    }
  });

export type PublicConsentWire = z.output<typeof PublicConsentSchema>;

/**
 * Forms plan P9 (W9, D253): the client's previous answers on a health form link, sealed by her app with AES-256-GCM
 * and a key the server never receives (it travels only in the address's fragment). Opaque here: the shape and the size
 * are all the server checks; it never holds anything it could open. `iv` is the 12-byte nonce, `ct` the ciphertext
 * with its 16-byte tag, both base64url without padding.
 */
export const PrefillSchema = z.strictObject({
  v: z.literal(1),
  iv: z.string().regex(/^[A-Za-z0-9_-]{16}$/),
  ct: z
    .string()
    .min(22)
    .max(Math.ceil(((PREFILL.plainBytes + PREFILL.tagBytes) * 4) / 3))
    .regex(/^[A-Za-z0-9_-]+$/)
});

export type PrefillWire = z.output<typeof PrefillSchema>;
