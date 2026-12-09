// The health form's rules, pure: which questions apply, what is missing, and the `IntakePayload` that gets sealed
// (docs/06 section 3.4). Nothing here stores or sends anything; the answers exist only in the component that calls it.
// D55: there is no consent text, agreement or signature in the health form. D188 (G, D191): a consent by link is the
// professional's own text, signed on its own page; its rules and its `consentSignature` payload are at the end.

import type { FormContext, FormLinkContext, FormQuestion, PublicConsent } from '../../api/types';
import type { AnswerValue, ConsentInitial, ConsentSignaturePayload, IntakePayload } from '../../crypto/envelope';

export interface IntakeState {
  readonly answers: Readonly<Record<string, AnswerValue>>;
  /** What she wrote under a yes whose question asks for details (12.2, D198), by question key. */
  readonly details: Readonly<Record<string, string>>;
  readonly isForMinor: boolean;
  readonly minorName: string;
}

export const EMPTY_INTAKE: IntakeState = {
  answers: {},
  details: {},
  isForMinor: false,
  minorName: '',
};

/** The details field shows under a yes of a question that asks for them. */
export function showsDetails(question: FormQuestion, value: AnswerValue | undefined): boolean {
  return question.kind === 'yesNo' && question.asksDetails === true && value === true;
}

export function visibleQuestions(questions: readonly FormQuestion[], isForMinor: boolean): FormQuestion[] {
  return questions.filter((question) => question.audience === undefined || (question.audience === 'minor') === isForMinor);
}

export function isAnswered(value: AnswerValue | undefined): boolean {
  if (value === undefined) return false;
  if (typeof value === 'string') return value.trim() !== '';
  if (typeof value === 'boolean') return true;
  return value.length > 0;
}

/** Something is written or chosen that leaving the page would lose. */
export function hasIntakeAnswers(state: IntakeState): boolean {
  return Object.values(state.answers).some(isAnswered) || Object.values(state.details).some((text) => text.trim() !== '') || state.minorName.trim() !== '';
}

/** `none` is exclusive in a multiple choice: choosing it clears the others, choosing another clears it. */
export function toggleChoice(current: readonly string[], value: string): string[] {
  if (current.includes(value)) return current.filter((item) => item !== value);
  if (value === 'none') return ['none'];
  return [...current.filter((item) => item !== 'none'), value];
}

export type IntakeProblem = { readonly field: 'question'; readonly key: string } | { readonly field: 'minorName' };

/** What stands between her and "Submit": every required question and, for a minor, the minor's name. */
export function intakeProblems(state: IntakeState, questions: readonly FormQuestion[]): IntakeProblem[] {
  const problems: IntakeProblem[] = [];
  for (const question of visibleQuestions(questions, state.isForMinor)) {
    if (question.required === true && !isAnswered(state.answers[question.key])) problems.push({ field: 'question', key: question.key });
  }
  if (state.isForMinor && state.minorName.trim().length < 2) problems.push({ field: 'minorName' });
  return problems;
}

/**
 * The page reads a booking's context; a form link (FORMS-B) opens the same health form with no booking behind it: no
 * booking id, no "already sent this year" (the link itself is answered once) and no check-in.
 */
export function healthFormContext(link: FormLinkContext, formVersion: string, questions: readonly FormQuestion[]): FormContext {
  return {
    professional: link.professional,
    bookingId: '',
    client: { firstName: '' },
    inboxKey: link.inboxKey,
    intake: { available: true, completedWithin12Months: false, formVersion, questions },
    checkIn: { available: false },
  };
}

export interface BuildContext {
  readonly context: FormContext;
  readonly localeId: string;
  readonly now: Date;
  /** The form link the form came through (FORMS-B); the booking id is empty then, because no visit is behind it. */
  readonly linkId?: string;
}

// MARK: - Consent by link (D188 G3-G4, D191, canvas 12.3)

export type GuardianRelation = 'mother' | 'father' | 'otherGuardian';

/** What the consent page holds while she signs: nothing of it is stored or sent until it is sealed. */
export interface ConsentState {
  /** "I have read and agree", unticked at the start. */
  readonly agreed: boolean;
  readonly agreedAt?: Date;
  /** Her full name, or the guardian's for a client under 18. */
  readonly signedName: string;
  readonly isForMinor: boolean;
  /** "You are": how the guardian is related to her (only for a minor). */
  readonly relation?: GuardianRelation;
  /** The drawn signature as a PNG, base64; absent until she draws. */
  readonly signaturePng?: string;
  /** The front-camera photo as a JPEG, base64; asked only when the consent says so. */
  readonly selfieJpeg?: string;
  /** D227: the pages of her document she initialled, when the consent asks for initials. */
  readonly initials?: readonly ConsentInitial[];
  /** D227: the separate image-use tick (her professional's own words); signing without it is allowed. */
  readonly imageUse?: boolean;
}

export const EMPTY_CONSENT: ConsentState = { agreed: false, signedName: '', isForMinor: false };

/** The limits the app (`ConsentSignature`, `ConsentGuardian`) and the server (`CONSENT`) hold, in decoded bytes. */
export const CONSENT_LIMITS = { nameChars: 120, signatureBytes: 64 * 1024, selfieBytes: 400 * 1024, selfieSide: 1024 } as const;

export type ConsentProblem = 'initials' | 'agree' | 'name' | 'relation' | 'signature' | 'selfie';

/** D227: the consent asks for initials on every page of its document; how many pages that is (0: none asked). */
export function initialsAsked(consent: PublicConsent): number {
  return consent.asksInitials === true ? (consent.document?.pages.length ?? 0) : 0;
}

/** Every page of the document has her initials, once each, when the consent asks for them. */
export function hasEveryInitial(initials: readonly ConsentInitial[] | undefined, consent: PublicConsent): boolean {
  const pages = initialsAsked(consent);
  if (pages === 0) return true;
  const done = new Set((initials ?? []).filter((initial) => initial.page >= 0 && initial.page < pages).map((initial) => initial.page));
  return done.size === pages;
}

/** The decoded size of a base64 string (standard alphabet, with or without padding). */
export function base64Bytes(base64: string): number {
  const padding = base64.endsWith('==') ? 2 : base64.endsWith('=') ? 1 : 0;
  return Math.floor((base64.length * 3) / 4) - padding;
}

/**
 * What stands between her and "Sign", in the page's order: her initials on every page when asked (D227), the box, a full name (two words at least, like a signature
 * on paper), for a minor the guardian's relation, the drawing, and the selfie when the consent asks for one.
 */
export function consentProblems(state: ConsentState, consent: PublicConsent): ConsentProblem[] {
  const problems: ConsentProblem[] = [];
  if (!hasEveryInitial(state.initials, consent)) problems.push('initials');
  if (!state.agreed) problems.push('agree');
  const name = state.signedName.trim();
  if (name.split(/\s+/u).filter((word) => word !== '').length < 2 || name.length > CONSENT_LIMITS.nameChars) problems.push('name');
  if (state.isForMinor && state.relation === undefined) problems.push('relation');
  if (state.signaturePng === undefined || state.signaturePng === '' || base64Bytes(state.signaturePng) > CONSENT_LIMITS.signatureBytes) {
    problems.push('signature');
  }
  if (consent.asksSelfie && (state.selfieJpeg === undefined || state.selfieJpeg === '' || base64Bytes(state.selfieJpeg) > CONSENT_LIMITS.selfieBytes)) {
    problems.push('selfie');
  }
  return problems;
}

/** Where the signature belongs: the consent link it was made for, or (G7, D200) the booking whose page asked for it. */
export interface ConsentBuildInput {
  readonly linkId?: string;
  readonly bookingId?: string;
  readonly localeId: string;
  readonly now: Date;
}

/**
 * The `consentSignature` plaintext. It echoes the version and the hash of the words the page showed, so the app files
 * the signature against exactly those words. For a minor, the name typed is the guardian's, and it signs as such.
 * Throws when `consentProblems` is not empty: the page never seals an incomplete signature.
 */
export function buildConsentSignaturePayload(state: ConsentState, consent: PublicConsent, input: ConsentBuildInput): ConsentSignaturePayload {
  if (consentProblems(state, consent).length > 0 || state.signaturePng === undefined) throw new Error('the signature is not complete');
  const name = state.signedName.trim();
  return {
    schema: 1,
    ...(input.linkId === undefined ? {} : { linkId: input.linkId }),
    ...(input.bookingId === undefined ? {} : { bookingId: input.bookingId }),
    consentID: consent.consentID,
    version: consent.version,
    textHash: consent.textHash,
    localeId: input.localeId,
    signedName: name,
    ...(state.isForMinor ? { guardian: { name, relation: state.relation ?? 'otherGuardian' } } : {}),
    signaturePng: state.signaturePng,
    ...(consent.asksSelfie && state.selfieJpeg !== undefined ? { selfieJpeg: state.selfieJpeg } : {}),
    ...(initialsAsked(consent) > 0 ? { initials: [...(state.initials ?? [])].filter((initial) => initial.page < initialsAsked(consent)).sort((a, b) => a.page - b.page) } : {}),
    ...(consent.imageUse === undefined ? {} : { imageUse: state.imageUse === true }),
    agreedAt: (state.agreedAt ?? input.now).toISOString(),
    submittedAt: input.now.toISOString(),
  };
}

export function buildIntakePayload(state: IntakeState, input: BuildContext): IntakePayload {
  const visible = visibleQuestions(input.context.intake.questions, state.isForMinor);
  const answers: Record<string, AnswerValue> = {};
  const details: Record<string, string> = {};
  for (const question of visible) {
    const value = state.answers[question.key];
    // An unanswered optional question is left out, never sent as an empty string.
    if (value !== undefined && isAnswered(value)) answers[question.key] = typeof value === 'string' ? value.trim() : value;
    // A detail travels only beside the yes it explains: written, then the answer changed to no, it stays behind.
    const detail = state.details[question.key]?.trim() ?? '';
    if (showsDetails(question, value) && detail !== '') details[question.key] = detail;
  }
  return {
    schema: 2,
    bookingId: input.context.bookingId,
    ...(input.linkId === undefined ? {} : { linkId: input.linkId }),
    localeId: input.localeId,
    formVersion: input.context.intake.formVersion,
    answers,
    ...(Object.keys(details).length === 0 ? {} : { details }),
    isForMinor: state.isForMinor,
    ...(state.isForMinor ? { minorName: state.minorName.trim() } : {}),
    submittedAt: input.now.toISOString(),
  };
}
