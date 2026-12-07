// F3: the rules of the photo and file steps (forms plan C, photos canvas "Rules and limits") and the one-by-one sends,
// where one failed photo never costs the others and a retry sends the same sealed bytes.

import { describe, expect, it } from 'vitest';

import { ApiError } from '../../src/api/errors';
import type { InboxKey, SealedEnvelope } from '../../src/api/types';
import { makeItemSender } from '../../src/routes/form/requests/itemSender';
import {
  FILE_COUNT,
  MAX_FILE_BYTES,
  PHOTO_COUNT,
  clampCount,
  fileProblem,
  fileRoom,
  fileVerdict,
  needsAuthorization,
  overFormLimit,
  photoProblem,
  photoRoom,
  sizeText,
  takeRoom,
} from '../../src/routes/form/requests/requestRules';
import type { FileRequest, PhotoRequest, PickedFile, PickedPhoto } from '../../src/routes/form/requests/types';
import { AUTO_RETRY_DELAYS_MS, allSent, failedIds, sentCount, uploadItems, withUpload, type UploadState, type Uploads } from '../../src/routes/form/requests/uploadQueue';
import type { PublicForm, PublicFormQuestion } from '../../src/api/types';
import { NO_ITEMS, firstRequestProblem, itemEntries, itemRefs, photoRequestOf, fileRequestOf } from '../../src/routes/form/requests/formRequests';

function makePhotoRequest(change: Partial<PhotoRequest> = {}): PhotoRequest {
  return { id: 'face', text: 'Face photos', details: '', purpose: 'before', count: 3, isRequired: true, showTips: true, labels: [], ...change };
}

function makeFileRequest(change: Partial<FileRequest> = {}): FileRequest {
  return { id: 'exams', text: 'Recent exams', details: '', count: 2, isRequired: false, ...change };
}

function makePhotos(count: number): PickedPhoto[] {
  return Array.from({ length: count }, (_, index) => ({ id: `p${String(index)}`, requestId: 'face', dataUrl: '', base64: 'AA', width: 10, height: 10, bytes: 1 }));
}

function makeFiles(count: number): PickedFile[] {
  return Array.from({ length: count }, (_, index) => ({ id: `f${String(index)}`, requestId: 'exams', name: `exam-${String(index)}.pdf`, kind: 'pdf' as const, mime: 'application/pdf' as const, base64: 'AA', bytes: 1 }));
}

describe('photo and file requests', () => {
  it('keeps counts inside the builder limits: photos 1 to 6, files 1 to 3', () => {
    expect(clampCount(0, PHOTO_COUNT)).toBe(1);
    expect(clampCount(9, PHOTO_COUNT)).toBe(6);
    expect(clampCount(Number.NaN, FILE_COUNT)).toBe(1);
    expect(clampCount(2.6, FILE_COUNT)).toBe(3);
  });

  it('a count is a ceiling: a required photo request needs one photo, an optional one none (F1, the app)', () => {
    expect(photoProblem(makePhotoRequest(), [])).toBe('photos');
    expect(photoProblem(makePhotoRequest(), makePhotos(1))).toBeNull();
    expect(photoProblem(makePhotoRequest({ isRequired: false }), [])).toBeNull();
  });

  it('a file count is a ceiling: required means one file', () => {
    expect(fileProblem(makeFileRequest({ isRequired: true }), [])).toBe('files');
    expect(fileProblem(makeFileRequest({ isRequired: true }), makeFiles(1))).toBeNull();
    expect(fileProblem(makeFileRequest(), [])).toBeNull();
  });

  it('says how many more fit, and cuts a pick to the room left', () => {
    expect(photoRoom(makePhotoRequest(), makePhotos(1))).toBe(2);
    expect(photoRoom(makePhotoRequest(), makePhotos(5))).toBe(0);
    expect(fileRoom(makeFileRequest(), makeFiles(1))).toBe(1);
    expect(takeRoom(['a', 'b', 'c'], 2)).toEqual({ taken: ['a', 'b'], left: 1 });
    expect(takeRoom(['a'], 0)).toEqual({ taken: [], left: 1 });
  });

  it('takes PDFs and photos up to 10 MB, by type or (HEIC without a type) by name', () => {
    expect(fileVerdict({ name: 'exam.pdf', type: 'application/pdf', size: 1000 })).toEqual({ kind: 'pdf' });
    expect(fileVerdict({ name: 'exam.PDF', type: '', size: 1000 })).toEqual({ kind: 'pdf' });
    expect(fileVerdict({ name: 'IMG_1.HEIC', type: '', size: 1000 })).toEqual({ kind: 'image' });
    expect(fileVerdict({ name: 'scan.png', type: 'image/png', size: MAX_FILE_BYTES })).toEqual({ kind: 'image' });
    expect(fileVerdict({ name: 'big.pdf', type: 'application/pdf', size: MAX_FILE_BYTES + 1 })).toEqual({ refused: 'size' });
    expect(fileVerdict({ name: 'notes.docx', type: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', size: 10 })).toEqual({ refused: 'type' });
    expect(fileVerdict({ name: 'movie.mov', type: 'video/quicktime', size: 10 })).toEqual({ refused: 'type' });
  });

  it('asks for the authorization only when something is about to be sent, and caps a form at twenty items', () => {
    expect(needsAuthorization([], [])).toBe(false);
    expect(needsAuthorization(makePhotos(1), [])).toBe(true);
    expect(needsAuthorization([], makeFiles(1))).toBe(true);
    expect(overFormLimit(makePhotos(18), makeFiles(2))).toBe(false);
    expect(overFormLimit(makePhotos(18), makeFiles(3))).toBe(true);
  });

  it('writes sizes in the page language, with Western digits in Arabic', () => {
    expect(sizeText(820 * 1024, 'en')).toBe('820 kB');
    expect(sizeText(2.4 * 1024 * 1024, 'en')).toBe('2.4 MB');
    expect(sizeText(2.4 * 1024 * 1024, 'pt-BR')).toBe('2,4 MB');
    expect(sizeText(300, 'en')).toBe('1 kB');
    expect(sizeText(820 * 1024, 'ar-u-nu-latn')).toMatch(/820/);
  });
});

describe('sending items one by one', () => {
  const noWait = (): Promise<void> => Promise.resolve();

  function run(ids: readonly string[], fails: Record<string, number | 'always' | 'final'>, before: Uploads = {}): Promise<{ result: Awaited<ReturnType<typeof uploadItems>>; uploads: Uploads; calls: string[] }> {
    let uploads = before;
    const calls: string[] = [];
    const counts = new Map<string, number>();
    return uploadItems(ids, before, {
      send: (id) => {
        calls.push(id);
        const seen = (counts.get(id) ?? 0) + 1;
        counts.set(id, seen);
        const rule = fails[id];
        if (rule === 'final') return Promise.reject(new Error('final'));
        if (rule === 'always' || (typeof rule === 'number' && seen <= rule)) return Promise.reject(new Error('network'));
        return Promise.resolve();
      },
      classify: (error) => ((error as Error).message === 'final' ? 'final' : 'retry'),
      onChange: (id, state: UploadState) => {
        uploads = withUpload(uploads, id, state);
      },
      wait: noWait,
    }).then((result) => ({ result, uploads, calls }));
  }

  it('sends every item in order', async () => {
    const { result, uploads, calls } = await run(['a', 'b', 'c'], {});
    expect(calls).toEqual(['a', 'b', 'c']);
    expect(result).toEqual({ sent: ['a', 'b', 'c'], failed: [] });
    expect(allSent(['a', 'b', 'c'], uploads)).toBe(true);
  });

  it('tries a failure that may pass again by itself, then goes on', async () => {
    const { result, calls } = await run(['a', 'b'], { a: 1 });
    expect(calls).toEqual(['a', 'a', 'b']);
    expect(result.sent).toEqual(['a', 'b']);
  });

  it('one item that keeps failing waits for her, and the others still go', async () => {
    const { result, uploads, calls } = await run(['a', 'b', 'c'], { b: 'always' });
    expect(calls.filter((id) => id === 'b')).toHaveLength(AUTO_RETRY_DELAYS_MS.length + 1);
    expect(result).toEqual({ sent: ['a', 'c'], failed: ['b'] });
    expect(failedIds(['a', 'b', 'c'], uploads)).toEqual(['b']);
    expect(uploads['b']).toEqual({ status: 'failed', failure: 'retry' });
    expect(sentCount(['a', 'b', 'c'], uploads)).toBe(2);
    expect(allSent(['a', 'b', 'c'], uploads)).toBe(false);
  });

  it('a refusal is not tried again by itself', async () => {
    const { uploads, calls } = await run(['a'], { a: 'final' });
    expect(calls).toEqual(['a']);
    expect(uploads['a']).toEqual({ status: 'failed', failure: 'final' });
  });

  it('"Try again" sends only what did not go: what went is never sent twice', async () => {
    const first = await run(['a', 'b', 'c'], { b: 'always' });
    const again = await run(['a', 'b', 'c'], {}, first.uploads);
    expect(again.calls).toEqual(['b']);
    expect(allSent(['a', 'b', 'c'], again.uploads)).toBe(true);
  });
});

describe('the sealed envelope of each item', () => {
  const KEY: InboxKey = { alg: 'hpke-v1', pub: 'k1', keyId: 'id1' };
  const FRESH: InboxKey = { alg: 'hpke-v1', pub: 'k2', keyId: 'id2' };

  function makeSender(failures: Error[]): { sender: ReturnType<typeof makeItemSender>; sealed: string[]; sent: SealedEnvelope[] } {
    const sealed: string[] = [];
    const sent: SealedEnvelope[] = [];
    let counter = 0;
    const sender = makeItemSender(
      { token: 'tok', link: 'form', kindOf: () => 'form', payloadOf: (id) => ({ id }), inboxKey: KEY, freshKey: () => Promise.resolve(FRESH) },
      {
        seal: (request) => {
          counter += 1;
          sealed.push(`${(request.payload as { id: string }).id}@${request.inboxKey.keyId}`);
          return Promise.resolve({ v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: request.inboxKey.keyId, kind: request.kind, itemId: `item${String(counter)}`, enc: 'e', ct: 'c' } as SealedEnvelope);
        },
        send: (_token, envelope) => {
          sent.push(envelope);
          const failure = failures.shift();
          return failure === undefined ? Promise.resolve() : Promise.reject(failure);
        },
      },
    );
    return { sender, sealed, sent };
  }

  it('a retry of one item sends the same sealed bytes; another item gets its own envelope', async () => {
    const { sender, sealed, sent } = makeSender([new ApiError('network')]);
    await expect(sender.send('a')).rejects.toBeInstanceOf(ApiError);
    expect(sender.classify(new ApiError('network'))).toBe('retry');
    expect(sender.outcomeOf('a')?.kind).toBe('retry');
    await sender.send('a');
    await sender.send('b');
    expect(sealed).toEqual(['a@id1', 'b@id1']);
    expect(sent.map((envelope) => envelope.itemId)).toEqual(['item1', 'item1', 'item2']);
    expect(sender.outcomeOf('a')).toBeNull();
  });

  it('a rotated key found by one item serves the next', async () => {
    const { sender, sealed } = makeSender([new ApiError('keyMismatch')]);
    await sender.send('a');
    await sender.send('b');
    expect(sealed).toEqual(['a@id1', 'a@id2', 'b@id2']);
  });

  it('knows the envelope id each sent item went as, and none for one not sent or removed', async () => {
    const failures: Error[] = [new ApiError('keyMismatch')];
    const { sender } = makeSender(failures);
    await sender.send('a');
    failures.push(new ApiError('network'));
    await expect(sender.send('b')).rejects.toBeInstanceOf(ApiError);
    // The first envelope was refused for its key: the one sealed to the new key is the one that went.
    expect(sender.itemIdOf('a')).toBe('item2');
    expect(sender.itemIdOf('b')).toBeNull();
    sender.forget('a');
    expect(sender.itemIdOf('a')).toBeNull();
  });

  it('reads a refusal and an ended link as final', () => {
    const { sender } = makeSender([]);
    expect(sender.classify(new ApiError('tooLarge'))).toBe('final');
    expect(sender.classify(new ApiError('expired'))).toBe('final');
  });
});

describe('her form\'s requests on the page', () => {
  const photoQuestion: PublicFormQuestion = { id: 'p', text: 'Face photos', kind: 'photo', isRequired: true, options: [], photo: { purpose: 'progress', count: 3, showsTips: false } };
  const fileQuestion: PublicFormQuestion = { id: 'f', text: 'Exams', kind: 'file', isRequired: false, options: [], file: { count: 2 } };
  const textQuestion: PublicFormQuestion = { id: 't', text: 'Anything else?', kind: 'text', isRequired: false, options: [] };
  const form: PublicForm = { formID: 'form', version: 1, title: 'Follow-up', details: '', questions: [textQuestion, photoQuestion, fileQuestion] };

  it('reads a published request as the step\'s request', () => {
    expect(photoRequestOf(photoQuestion)).toEqual({ id: 'p', text: 'Face photos', details: '', purpose: 'progress', count: 3, isRequired: true, showTips: false, labels: [] });
    // D199: how to take them, in her words, goes under the step's title.
    const withDetails: PublicFormQuestion = { ...photoQuestion, photo: { purpose: 'before', count: 1, showsTips: true, details: 'From the front, in daylight' } };
    expect(photoRequestOf(withDetails).details).toBe('From the front, in daylight');
    expect(fileRequestOf(fileQuestion)).toEqual({ id: 'f', text: 'Exams', details: '', count: 2, isRequired: false });
  });

  it('lists the items in the form\'s order, each with its place in its request', () => {
    const picked = { photos: { p: makePhotos(2) }, files: { f: makeFiles(1) } };
    expect(itemEntries(form, picked).map((entry) => [entry.question.id, entry.index, entry.kind])).toEqual([['p', 0, 'photo'], ['p', 1, 'photo'], ['f', 0, 'file']]);
  });

  it('finds the first required request with nothing picked', () => {
    expect(firstRequestProblem(form, NO_ITEMS)).toBe(1);
    expect(firstRequestProblem(form, { photos: { p: makePhotos(1) }, files: {} })).toBeNull();
  });

  it('lists the sent items for the answer, and nothing while one has not gone', () => {
    const entries = itemEntries(form, { photos: { p: makePhotos(1) }, files: { f: makeFiles(1) } });
    const ids = new Map(entries.map((entry, index) => [entry.id, `env${String(index)}`]));
    expect(itemRefs(entries, (id) => ids.get(id) ?? null)).toEqual([
      { itemId: 'env0', questionID: 'p', kind: 'photo' },
      { itemId: 'env1', questionID: 'f', kind: 'file' },
    ]);
    expect(itemRefs(entries, () => null)).toBeNull();
  });
});
