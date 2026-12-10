import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import { EnvelopeSchema } from '../contracts/common.js';
import type { Envelope } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import type { InboxItemDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, ms, refs } from '../lib/store.js';

/**
 * Hands the app one sealed envelope (docs/06 section 3.5, step 3). Small envelopes are also readable straight from
 * Firestore; this function is the way to get those kept in Cloud Storage. The server returns ciphertext it cannot open.
 */
export const getMailboxItem = defineUseCase({
  name: 'getMailboxItem',
  access: 'owner',
  ...contract.getMailboxItem,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'mailbox', uid, RATE.mailboxOwner);
    const item = dataOf<InboxItemDoc>(await refs(deps.db).inboxItem(uid, input.itemId).get());
    if (!item) throw new AppError('NOT_FOUND');

    let stored: unknown = item.envelope;
    if (stored === undefined && item.storagePath) {
      const bytes = await deps.blobs.get(item.storagePath);
      if (!bytes) throw new AppError('NOT_FOUND');
      try {
        stored = JSON.parse(bytes.toString('utf8'));
      } catch {
        stored = undefined;
      }
    }
    // SEC-20: what comes back is checked against the envelope schema in production too (not only by the test-time
    // output check): a damaged or foreign object is NOT_FOUND, never handed to the app as an envelope.
    const parsed = EnvelopeSchema.safeParse(stored);
    if (!parsed.success) {
      if (stored !== undefined) deps.log.warn('mailbox.envelopeInvalid', { itemId: input.itemId });
      throw new AppError('NOT_FOUND');
    }
    const envelope: Envelope = parsed.data;
    return {
      itemId: input.itemId,
      kind: item.kind,
      ...(item.bookingId === undefined ? {} : { bookingId: item.bookingId }),
      ...(item.formLinkId === undefined ? {} : { formLinkId: item.formLinkId }),
      createdAt: iso(ms(item.createdAt)),
      envelope
    };
  }
});
