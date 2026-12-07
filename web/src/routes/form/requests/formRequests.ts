// F3: the photo and file requests of her own form, read for the page's steps (forms plan C, D188). Pure: the published
// question becomes the step's request, the items picked are listed in the form's order with their place in their
// request, and the first request that still stops "Send" is found. The rules themselves are F1's (customForm.ts).

import type { PublicForm, PublicFormQuestion } from '../../../api/types';
import type { FormItemRef } from '../../../crypto/envelope';
import { isRequest, requestProblem } from '../customForm';
import type { FileRequest, PhotoRequest, PickedFile, PickedPhoto } from './types';

/** What she picked so far, per request (question id). In memory only. */
export interface PickedItems {
  readonly photos: Readonly<Record<string, readonly PickedPhoto[]>>;
  readonly files: Readonly<Record<string, readonly PickedFile[]>>;
}

export const NO_ITEMS: PickedItems = { photos: {}, files: {} };

/** One photo or file as it is sealed: its request, its place in it (0, 1, …), and what it is. */
export type ItemEntry =
  | { readonly id: string; readonly question: PublicFormQuestion; readonly index: number; readonly kind: 'photo'; readonly photo: PickedPhoto }
  | { readonly id: string; readonly question: PublicFormQuestion; readonly index: number; readonly kind: 'file'; readonly file: PickedFile };

export function photoRequestOf(question: PublicFormQuestion): PhotoRequest {
  return {
    id: question.id,
    text: question.text,
    // The question's words are the step's title; how to take them (D199) goes under it, when she wrote it.
    details: question.photo?.details ?? '',
    purpose: question.photo?.purpose ?? 'before',
    count: question.photo?.count ?? 1,
    isRequired: question.isRequired,
    showTips: question.photo?.showsTips ?? true,
    labels: question.photo?.labels ?? [],
  };
}

export function fileRequestOf(question: PublicFormQuestion): FileRequest {
  return { id: question.id, text: question.text, details: '', count: question.file?.count ?? 1, isRequired: question.isRequired };
}

/** How many she picked for one request. */
export function pickedCount(question: PublicFormQuestion, picked: PickedItems): number {
  if (question.kind === 'photo') return picked.photos[question.id]?.length ?? 0;
  if (question.kind === 'file') return picked.files[question.id]?.length ?? 0;
  return 0;
}

/** Every item in the form's order, each with its place in its request. */
export function itemEntries(form: PublicForm, picked: PickedItems): ItemEntry[] {
  return form.questions.flatMap((question): ItemEntry[] => {
    if (question.kind === 'photo') return (picked.photos[question.id] ?? []).map((photo, index) => ({ id: photo.id, question, index, kind: 'photo', photo }));
    if (question.kind === 'file') return (picked.files[question.id] ?? []).map((file, index) => ({ id: file.id, question, index, kind: 'file', file }));
    return [];
  });
}

/** The first request (by question index) that still stops "Send": a required one with nothing picked. */
export function firstRequestProblem(form: PublicForm, picked: PickedItems): number | null {
  const index = form.questions.findIndex((question) => isRequest(question) && requestProblem(question, pickedCount(question, picked)) !== null);
  return index < 0 ? null : index;
}

/** What the answer lists (F1's `items`): each sent item's envelope id; null while one has not gone yet. */
export function itemRefs(entries: readonly ItemEntry[], itemIdOf: (id: string) => string | null): FormItemRef[] | null {
  const refs: FormItemRef[] = [];
  for (const entry of entries) {
    const itemId = itemIdOf(entry.id);
    if (itemId === null) return null;
    refs.push({ itemId, questionID: entry.question.id, kind: entry.kind });
  }
  return refs;
}
