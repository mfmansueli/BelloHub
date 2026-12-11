import { FieldPath } from 'firebase-admin/firestore';
import type { Transaction } from 'firebase-admin/firestore';

import type { Deps } from '../app/Deps.js';
import { defineUseCase } from '../app/UseCase.js';
import { MAX_AVATARS_PER_BOOKING, MAX_SEALED_PER_BOOKING, RATE, SIZE } from '../config/limits.js';
import type { Envelope } from '../contracts/common.js';
import * as contract from '../contracts/public.js';
import { checkInAvailable, findBookingByToken, tokenHash, unproven } from '../lib/bookingAccess.js';
import { writeContact } from '../lib/contacts.js';
import { base64urlByteLength, sha256Hex } from '../lib/crypto.js';
import type { AccountDoc, BookingDoc, ContactDoc, FormLinkDoc, InboxItemDoc } from '../lib/docs.js';
import { ACTIVE_BOOKING_STATUSES } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { envelopeKindFor, findFormLinkByToken, formLinkTokenHash, isFormItemKind, itemDecision } from '../lib/formLinks.js';
import type { FormItemKind, TokenFormLink } from '../lib/formLinks.js';
import { acceptsKey } from '../lib/keyring.js';
import { consumeRates } from '../lib/rateLimit.js';
import { envelopeExpiresAt } from '../lib/rules.js';
import type { Reader } from '../lib/store.js';
import { dataOf, plainReader, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

const PLAINTEXT_CAP = {
  intake: SIZE.intakeBytes,
  checkin: SIZE.checkinBytes,
  datarequest: SIZE.dataRequestBytes,
  form: SIZE.formBytes,
  avatar: SIZE.avatarBytes,
  formPhoto: SIZE.formPhotoBytes,
  formFile: SIZE.formFileBytes,
  consentSignature: SIZE.consentSignatureBytes,
  address: SIZE.addressBytes
} as const;

/**
 * Where an envelope goes and what storing it changes besides the item, resolved from the link the page holds (a
 * booking's manage link, or a FORMS-B form link). `settled` runs before the Storage object is paid for: `true` means
 * this exact envelope was already taken (nothing to store). `prepare` runs inside the transaction: every read first,
 * then it hands back the writes that go with the item.
 */
interface SealedTarget {
  ownerUid: string;
  origin: Pick<InboxItemDoc, 'bookingId' | 'formLinkId'>;
  settled(ctHash: string): Promise<boolean>;
  prepare(reader: Reader, ctHash: string): Promise<(tx: Transaction) => void>;
}

async function bookingTarget(deps: Deps, token: string, envelope: Envelope, now: number): Promise<SealedTarget> {
  const r = refs(deps.db);
  const booking = await findBookingByToken(plainReader, deps.db, token, now);
  // Her own forms, their photos and files, and a consent travel only through their own link (FORMS-B, D188): the
  // booking page never asks for a signature (D235).
  if (['form', 'formPhoto', 'formFile', 'consentSignature'].includes(envelope.kind)) throw new AppError('KIND_MISMATCH');
  // A form for a visit that was cancelled or declined makes no sense; a data request is allowed whatever happened.
  if (envelope.kind !== 'datarequest' && ['cancelledByClient', 'cancelledByPro', 'declined'].includes(booking.data.status)) {
    throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
  }
  // D177: her photo goes only with a visit that is still ahead of her (a request or a confirmed booking), and at most
  // twice per booking. The count is on the booking, so it does not reset when the app collects the photo.
  const avatar = envelope.kind === 'avatar';
  const checkAvatar = (data: BookingDoc): void => {
    if (!ACTIVE_BOOKING_STATUSES.includes(data.status)) throw new AppError('BOOKING_NOT_ACTIVE', { status: data.status });
    if ((data.avatarItems ?? 0) >= MAX_AVATARS_PER_BOOKING) throw new AppError('RATE_LIMITED', { maxItems: MAX_AVATARS_PER_BOOKING });
  };
  if (avatar) checkAvatar(booking.data);
  // SEC-09: a request nobody proved (WhatsApp, D58) takes no health form or check-in until she approves it, so a
  // made-up request cannot fill her mailbox; its address and photo stay (they are capped and only wake the app).
  if ((envelope.kind === 'intake' || envelope.kind === 'checkin') && unproven(booking.data)) {
    throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
  }
  // SEC-09: a check-in is taken only while its page is open (after the visit, until its links lapse), as
  // `getFormContext.checkIn.available` tells the page.
  if (envelope.kind === 'checkin' && !checkInAvailable(booking.data, now)) {
    throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
  }
  // D236: the address goes only with a home visit that is still ahead of her (a request or a confirmed booking): the
  // first one with the booking, a new one when the client moves the visit and changes it.
  if (envelope.kind === 'address') {
    if (booking.data.atClientHome !== true) throw new AppError('KIND_MISMATCH');
    if (!ACTIVE_BOOKING_STATUSES.includes(booking.data.status)) throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
  }
  const ownerUid = booking.data.ownerUid;
  // One link cannot fill her mailbox: past the cap the client waits for the app to collect (checked again in the
  // transaction, before the Storage object is paid for here).
  const unacknowledged = r.inboxItems(ownerUid).where('bookingId', '==', booking.id).select();
  return {
    ownerUid,
    origin: { bookingId: booking.id },
    async settled() {
      if ((await unacknowledged.get()).size >= MAX_SEALED_PER_BOOKING) throw new AppError('RATE_LIMITED', { maxItems: MAX_SEALED_PER_BOOKING });
      return false;
    },
    async prepare(reader) {
      if ((await reader.query(unacknowledged)).size >= MAX_SEALED_PER_BOOKING) {
        throw new AppError('RATE_LIMITED', { maxItems: MAX_SEALED_PER_BOOKING });
      }
      const contact = dataOf<ContactDoc>(await reader.doc(r.contact(ownerUid, booking.data.phoneHash)));
      // Read again inside the transaction: two photos sent at the same moment cannot both pass the cap.
      const current = avatar ? dataOf<BookingDoc>(await reader.doc(booking.ref)) : undefined;
      if (avatar) {
        if (!current) throw new AppError('NOT_FOUND');
        checkAvatar(current);
      }
      return (tx) => {
        if (avatar) {
          tx.update(booking.ref, { avatarItems: (current?.avatarItems ?? 0) + 1 });
          return;
        }
        if (envelope.kind !== 'intake') return;
        tx.update(booking.ref, { intakeSubmittedAt: ts(now), updatedAt: ts(now) });
        writeContact(tx, r, ownerUid, booking.data.phoneHash, contact, { lastIntakeAt: ts(now) }, now);
      };
    }
  };
}

/** The link as read again inside the write: gone (purged, her client deleted) or cancelled while the client was answering. */
function stillOpen(current: FormLinkDoc | undefined): FormLinkDoc {
  if (!current) throw new AppError('NOT_FOUND');
  if (current.cancelledAt !== undefined) throw new AppError('LINK_CANCELLED');
  return current;
}

/**
 * FORMS-B: one answer per form link. The first envelope sets `answeredAt` (with its item id and ciphertext hash);
 * the same envelope again is a success, also after the app collected it; any other is ALREADY_ANSWERED. Nothing else
 * is written: the server does not know the client, so there is no booking or contact to touch.
 */
async function formLinkTarget(deps: Deps, token: string, envelope: Envelope, now: number): Promise<SealedTarget> {
  const link = await findFormLinkByToken(plainReader, deps.db, token, now);
  if (isFormItemKind(envelope.kind)) return formItemTarget(link, envelope.kind, envelope);
  if (envelope.kind !== envelopeKindFor(link.data.kind)) throw new AppError('KIND_MISMATCH');
  const answeredBy = (data: FormLinkDoc, ctHash: string): 'open' | 'same' | 'other' => {
    if (data.answeredAt === undefined) return 'open';
    return data.answeredItemId === envelope.itemId && data.answeredCtHash === ctHash ? 'same' : 'other';
  };
  return {
    ownerUid: link.data.ownerUid,
    origin: { formLinkId: link.id },
    settled(ctHash) {
      const state = answeredBy(link.data, ctHash);
      if (state === 'other') return Promise.reject(new AppError('ALREADY_ANSWERED'));
      return Promise.resolve(state === 'same');
    },
    async prepare(reader, ctHash) {
      const current = stillOpen(dataOf<FormLinkDoc>(await reader.doc(link.ref)));
      if (answeredBy(current, ctHash) !== 'open') throw new AppError('ALREADY_ANSWERED');
      return (tx) => {
        tx.update(link.ref, { answeredAt: ts(now), answeredItemId: envelope.itemId, answeredCtHash: ctHash });
      };
    }
  };
}

/**
 * D188 (SEC-09): one photo or file of her own form, each in its own envelope, sent before the answer. A link takes
 * as many of each kind as its form asks for (`photoSlots`, `fileSlots`), never after the answer, and the same envelope
 * again is a success (also after the app collected it): `itemDecision`. The link records each item id with its
 * ciphertext hash in the same transaction as the item, so two photos sent at once cannot both take the last slot.
 */
function formItemTarget(link: TokenFormLink, kind: FormItemKind, envelope: Envelope): SealedTarget {
  const refuse = (decision: ReturnType<typeof itemDecision>): AppError | undefined =>
    decision.outcome === 'refused'
      ? new AppError(decision.code, decision.maxItems === undefined ? undefined : { maxItems: decision.maxItems })
      : undefined;
  const first = itemDecision(link.data, kind, envelope.itemId, '');
  // Before any hash is known: a kind the form never asks for, or every slot taken, stops here (a retry of a known item
  // is told apart by its hash in `settled`).
  const early = first.outcome === 'refused' && first.code !== 'ALREADY_ANSWERED' ? refuse(first) : undefined;
  if (early) throw early;
  return {
    ownerUid: link.data.ownerUid,
    origin: { formLinkId: link.id },
    settled(ctHash) {
      const decision = itemDecision(link.data, kind, envelope.itemId, ctHash);
      const error = refuse(decision);
      if (error) return Promise.reject(error);
      return Promise.resolve(decision.outcome === 'same');
    },
    async prepare(reader, ctHash) {
      const current = stillOpen(dataOf<FormLinkDoc>(await reader.doc(link.ref)));
      const decision = itemDecision(current, kind, envelope.itemId, ctHash);
      const error = refuse(decision);
      if (error) throw error;
      if (decision.outcome === 'same') throw new AppError('ALREADY_ANSWERED');
      return (tx) => {
        tx.update(link.ref, new FieldPath('items', envelope.itemId), { kind, ctHash });
      };
    }
  };
}

/**
 * The sealed mailbox, client side (docs/06 section 3.5): stores an opaque envelope and nothing else. The server checks
 * who may send (a valid link: a booking's, or a form link with `link: "form"`), where it goes (a key the professional
 * really holds), how big it is, and how often; it never opens the envelope and never logs it. Expires after 30 days
 * unless the app acknowledges it first (D30).
 */
export const submitSealed = defineUseCase({
  name: 'submitSealed',
  access: 'token',
  ...contract.submitSealed,
  async handle(deps, input, ctx) {
    const { envelope } = input;
    const viaFormLink = input.link === 'form';
    await consumeRates(deps, [
      viaFormLink
        ? { scope: 'sealedFormLink', subject: formLinkTokenHash(input.token), rate: RATE.sealedFormLink }
        : { scope: 'sealedBooking', subject: tokenHash(input.token), rate: RATE.sealedBooking },
      { scope: 'sealedIp', subject: ctx.ipHash, rate: RATE.sealedIp }
    ]);

    const sizeBytes = base64urlByteLength(envelope.ct);
    const cap = PLAINTEXT_CAP[envelope.kind] + SIZE.envelopeSlackBytes;
    if (sizeBytes > cap) throw new AppError('PAYLOAD_TOO_LARGE', { maxBytes: cap });

    const now = deps.now();
    const r = refs(deps.db);
    const target = viaFormLink
      ? await formLinkTarget(deps, input.token, envelope, now)
      : await bookingTarget(deps, input.token, envelope, now);
    const { ownerUid } = target;
    // The current key, or one retired less than 24 h ago and not reported compromised (D51).
    const account = dataOf<AccountDoc>(await r.account(ownerUid).get());
    if (!account || !acceptsKey(account.inboxKeyring, envelope.keyId, now)) throw new AppError('KEY_MISMATCH');

    const ctHash = sha256Hex(envelope.ct);
    const itemRef = r.inboxItem(ownerUid, envelope.itemId);
    const existing = dataOf<InboxItemDoc>(await itemRef.get());
    if (existing) {
      // A retry of the same envelope is a success; a different ciphertext under the same id is never accepted.
      if (existing.ctHash === ctHash) return { ok: true as const };
      throw new AppError('CONFLICT');
    }
    if (await target.settled(ctHash)) return { ok: true as const };

    const inline = sizeBytes <= SIZE.inlineBytes;
    // The object name carries the ciphertext hash: two different envelopes racing under one item id get two objects,
    // so the loser's clean-up can never remove the winner's bytes.
    const storagePath = `inbox/${ownerUid}/${envelope.itemId}.${ctHash.slice(0, 16)}.json`;
    if (!inline) await deps.blobs.put(storagePath, Buffer.from(JSON.stringify(envelope), 'utf8'), 'application/json');

    const item: InboxItemDoc = {
      ownerUid,
      ...target.origin,
      kind: envelope.kind,
      keyId: envelope.keyId,
      sizeBytes,
      ctHash,
      createdAt: ts(now),
      expiresAt: ts(envelopeExpiresAt(now)),
      ...(inline ? { envelope } : { storagePath })
    };
    try {
      await runTransaction(deps.db, async (tx) => {
        const reader = txReader(tx);
        const again = await reader.doc(itemRef);
        if (again.exists) throw new AppError('CONFLICT');
        const writes = await target.prepare(reader, ctHash);
        tx.create(itemRef, item);
        writes(tx);
      });
    } catch (error) {
      if (error instanceof AppError && (error.code === 'CONFLICT' || error.code === 'ALREADY_ANSWERED')) {
        // The same envelope was stored by a parallel retry: it owns the Storage object, so leave it alone.
        const winner = dataOf<InboxItemDoc>(await itemRef.get());
        if (winner?.ctHash === ctHash) return { ok: true as const };
      }
      if (!inline) await deps.blobs.delete(storagePath);
      throw error;
    }
    deps.log.info('sealed.stored', { ownerUid, itemId: envelope.itemId, kind: envelope.kind, sizeBytes });
    return { ok: true as const };
  }
});
