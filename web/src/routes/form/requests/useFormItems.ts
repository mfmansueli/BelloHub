// F3: the photos and files of one form link while she answers (forms plan C4, D188). They live in this hook's state
// only. "Send" seals and sends each one in its own envelope, one at a time, before the answer; a failed one is tried
// again on its own and what went is never sent twice (uploadQueue.ts, itemSender.ts). The answer then lists them.

import { useMemo, useRef, useState } from 'preact/hooks';

import type { FormLinkContext, PublicForm } from '../../../api/types';
import type { FormItemRef } from '../../../crypto/envelope';
import { currentInboxKey } from '../../../crypto/submit';
import { buildFormItemPayload, itemKindOf } from '../customForm';
import type { SendOutcome } from '../sendOutcome';
import { NO_ITEMS, itemEntries, itemRefs, type ItemEntry, type PickedItems } from './formRequests';
import { makeItemSender } from './itemSender';
import type { PickedFile, PickedPhoto } from './types';
import { allSent, uploadItems, withUpload, type Uploads } from './uploadQueue';

export interface UploadRound {
  /** Every item is with her now. */
  readonly done: boolean;
  /** Why an item cannot go from this page (the link ended, the key, a refusal), when that is the case. */
  readonly outcome: SendOutcome | null;
}

export interface FormItems {
  readonly picked: PickedItems;
  readonly entries: readonly ItemEntry[];
  readonly uploads: Uploads;
  readonly uploading: boolean;
  /** The ids already sent: they stay, whatever she does on the steps. */
  readonly sent: ReadonlySet<string>;
  readonly setPhotos: (questionId: string, photos: readonly PickedPhoto[]) => void;
  readonly setFiles: (questionId: string, files: readonly PickedFile[]) => void;
  /** Sends what has not gone yet (or only `ids`), one by one. */
  readonly upload: (ids?: readonly string[]) => Promise<UploadRound>;
  /** The answer's `items`, once every item went. */
  readonly refs: () => FormItemRef[] | null;
  /** After the answer went: nothing she picked stays in memory. */
  readonly clear: () => void;
}

export function useFormItems(token: string, link: FormLinkContext, form: PublicForm, onChange: () => void): FormItems {
  const [picked, setPicked] = useState<PickedItems>(NO_ITEMS);
  const [uploads, setUploads] = useState<Uploads>({});
  const [uploading, setUploading] = useState(false);
  const entries = itemEntries(form, picked);
  // The sender reads the items as they are when it seals one, not as they were when it was made.
  const current = useRef<{ entries: readonly ItemEntry[]; uploads: Uploads }>({ entries, uploads });
  current.current.entries = entries;
  const sender = useMemo(() => {
    const entryOf = (id: string): ItemEntry => {
      const found = current.current.entries.find((entry) => entry.id === id);
      if (found === undefined) throw new Error('unknown item');
      return found;
    };
    return makeItemSender({
      token,
      link: 'form',
      kindOf: (id) => itemKindOf(entryOf(id).question),
      payloadOf: (id) => {
        const entry = entryOf(id);
        return buildFormItemPayload({
          linkId: link.linkId,
          question: entry.question,
          index: entry.index,
          contentType: entry.kind === 'photo' ? 'image/jpeg' : entry.file.mime,
          data: entry.kind === 'photo' ? entry.photo.base64 : entry.file.base64,
          ...(entry.kind === 'file' ? { fileName: entry.file.name } : {}),
          now: new Date(),
        });
      },
      inboxKey: link.inboxKey,
      freshKey: () => currentInboxKey(link.professional.slug),
    });
  }, [token, link]);

  const sent = new Set(entries.filter((entry) => uploads[entry.id]?.status === 'sent').map((entry) => entry.id));

  const replace = (ids: readonly string[], before: readonly { readonly id: string }[]): void => {
    // A removed item is forgotten: its envelope (never sent) goes with it.
    for (const item of before) {
      if (!ids.includes(item.id)) sender.forget(item.id);
    }
    onChange();
  };

  const upload = async (only?: readonly string[]): Promise<UploadRound> => {
    const ids = only ?? current.current.entries.map((entry) => entry.id);
    setUploading(true);
    const result = await uploadItems(ids, current.current.uploads, {
      send: sender.send,
      classify: sender.classify,
      onChange: (id, state) => {
        current.current.uploads = withUpload(current.current.uploads, id, state);
        setUploads(current.current.uploads);
      },
    });
    setUploading(false);
    const outcome = result.failed.map((id) => sender.outcomeOf(id)).find((each) => each !== null && each.kind !== 'retry') ?? null;
    return { done: allSent(current.current.entries.map((entry) => entry.id), current.current.uploads), outcome };
  };

  return {
    picked,
    entries,
    uploads,
    uploading,
    sent,
    setPhotos: (questionId, photos) => {
      replace(photos.map((photo) => photo.id), picked.photos[questionId] ?? []);
      setPicked((was) => ({ ...was, photos: { ...was.photos, [questionId]: photos } }));
    },
    setFiles: (questionId, files) => {
      replace(files.map((item) => item.id), picked.files[questionId] ?? []);
      setPicked((was) => ({ ...was, files: { ...was.files, [questionId]: files } }));
    },
    upload,
    refs: () => itemRefs(current.current.entries, sender.itemIdOf),
    clear: () => {
      setPicked(NO_ITEMS);
      current.current = { entries: [], uploads: {} };
      setUploads({});
    },
  };
}
