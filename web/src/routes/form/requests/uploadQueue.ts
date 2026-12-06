// F3: photos and files leave one by one, each in its own sealed envelope (plan section C4, "if the connection drops":
// what already went does not go again). This is the order and the state of those sends, pure apart from the `send`
// it is given: one item at a time (a slow connection is not split between photos), a short automatic second try for a
// failure that may pass, then the item waits as failed with its own "Try again", and the others go on.

export type UploadStatus = 'waiting' | 'sending' | 'sent' | 'failed';

/** Why an item stopped: a failure that may pass (network, a busy server) or one that will not (refused, too large). */
export type FailureKind = 'retry' | 'final';

export interface UploadState {
  readonly status: UploadStatus;
  readonly failure?: FailureKind;
}

export type Uploads = Readonly<Record<string, UploadState>>;

export interface UploadDeps {
  /** Seals (once) and sends one item; a retry of the same item sends the same sealed bytes. */
  readonly send: (id: string) => Promise<void>;
  /** Reads a failure: `retry` may pass on another try, `final` will not. */
  readonly classify: (error: unknown) => FailureKind;
  readonly onChange: (id: string, state: UploadState) => void;
  /** Waits between the automatic tries; the tests pass one that does not wait. */
  readonly wait?: (ms: number) => Promise<void>;
}

/** The automatic tries of one item before it waits for her "Try again": the first, then two more, a little apart. */
export const AUTO_RETRY_DELAYS_MS: readonly number[] = [1500, 4000];

const realWait = (ms: number): Promise<void> =>
  new Promise((resolve) => {
    setTimeout(resolve, ms);
  });

export interface UploadResult {
  readonly sent: readonly string[];
  readonly failed: readonly string[];
}

/**
 * Sends every item of `ids` that is not sent yet, in order. A failed item never stops the ones after it. Returns what
 * went and what did not; `uploads` is the state before the call (an item already sent is skipped).
 */
export async function uploadItems(ids: readonly string[], uploads: Uploads, deps: UploadDeps): Promise<UploadResult> {
  const wait = deps.wait ?? realWait;
  const sent: string[] = [];
  const failed: string[] = [];
  for (const id of ids) {
    if (uploads[id]?.status === 'sent') {
      sent.push(id);
      continue;
    }
    deps.onChange(id, { status: 'sending' });
    let failure: FailureKind | null = null;
    for (let attempt = 0; attempt <= AUTO_RETRY_DELAYS_MS.length; attempt += 1) {
      try {
        await deps.send(id);
        failure = null;
        break;
      } catch (error) {
        failure = deps.classify(error);
        if (failure === 'final' || attempt === AUTO_RETRY_DELAYS_MS.length) break;
        await wait(AUTO_RETRY_DELAYS_MS[attempt] ?? 0);
      }
    }
    if (failure === null) {
      sent.push(id);
      deps.onChange(id, { status: 'sent' });
    } else {
      failed.push(id);
      deps.onChange(id, { status: 'failed', failure });
    }
  }
  return { sent, failed };
}

/** Every item of `ids` has arrived: then, and only then, the answers go (the app shows a reply only when all of it came). */
export function allSent(ids: readonly string[], uploads: Uploads): boolean {
  return ids.every((id) => uploads[id]?.status === 'sent');
}

export function failedIds(ids: readonly string[], uploads: Uploads): string[] {
  return ids.filter((id) => uploads[id]?.status === 'failed');
}

export function sentCount(ids: readonly string[], uploads: Uploads): number {
  return ids.filter((id) => uploads[id]?.status === 'sent').length;
}

/** A state after one change, for a component's `setState`. */
export function withUpload(uploads: Uploads, id: string, state: UploadState): Uploads {
  return { ...uploads, [id]: state };
}
