// F3: one sealed envelope per photo or file (plan C4). Each item is sealed once and keeps its envelope in memory, so a
// retry sends the same bytes (the item id is single-use on the server); the key is shared, so a rotation found by one
// item (WEB-09) serves the next. Nothing is stored: the envelopes live in this closure and go with the page.

import type { InboxKey, SealedEnvelope } from '../../../api/types';
import type { PayloadKind } from '../../../crypto/envelope';
import { sealAndSend, type SealDeps } from '../../../crypto/submit';
import { sendOutcome, type SendOutcome } from '../sendOutcome';
import type { FailureKind } from './uploadQueue';

export interface ItemSenderInput {
  readonly token: string;
  readonly link: 'booking' | 'form';
  /** The sealed kind of one item and what goes inside it (F1's shapes, built only when the item is sealed). */
  readonly kindOf: (id: string) => PayloadKind;
  readonly payloadOf: (id: string) => object;
  /** The key the page loaded with; replaced by her current one after a rotation. */
  readonly inboxKey: InboxKey | null;
  readonly freshKey: () => Promise<InboxKey>;
}

export interface ItemSender {
  readonly send: (id: string) => Promise<void>;
  /** `retry` for what may pass on another try, `final` for what will not (the page reads `outcomeOf` then). */
  readonly classify: (error: unknown) => FailureKind;
  /** What the last failure of an item means for her (the link ended, the key, a refusal). */
  readonly outcomeOf: (id: string) => SendOutcome | null;
  /** An item she removed: its envelope is dropped. */
  readonly forget: (id: string) => void;
  /** The envelope's item id of a sent item, which the answer lists (F1's `FormItemRef`); null until it went. */
  readonly itemIdOf: (id: string) => string | null;
}

export function makeItemSender(input: ItemSenderInput, deps?: SealDeps): ItemSender {
  const envelopes = new Map<string, SealedEnvelope | null>();
  const outcomes = new Map<string, SendOutcome>();
  const sentAs = new Map<string, string>();
  let key: InboxKey | null = input.inboxKey;
  const sent = new Set<string>();
  return {
    send: async (id) => {
      outcomes.delete(id);
      try {
        await sealAndSend(
          {
            token: input.token,
            link: input.link,
            kind: input.kindOf(id),
            payload: () => input.payloadOf(id),
            hasPhoto: true,
            inboxKey: key,
            sealed: envelopes.get(id) ?? null,
            freshKey: input.freshKey,
            keep: (sealed, nextKey) => {
              // The last envelope sealed is the one that went: `keep(null, key)` follows its success.
              if (sealed !== null) sentAs.set(id, sealed.itemId);
              envelopes.set(id, sealed);
              key = nextKey;
            },
          },
          deps,
        );
        sent.add(id);
      } catch (error) {
        outcomes.set(id, sendOutcome(error, input.link));
        throw error;
      }
    },
    classify: (error) => (sendOutcome(error, input.link).kind === 'retry' ? 'retry' : 'final'),
    outcomeOf: (id) => outcomes.get(id) ?? null,
    forget: (id) => {
      envelopes.delete(id);
      outcomes.delete(id);
      sentAs.delete(id);
      sent.delete(id);
    },
    itemIdOf: (id) => (sent.has(id) ? (sentAs.get(id) ?? null) : null),
  };
}
