import type { DocumentReference, Firestore, Transaction } from 'firebase-admin/firestore';

import type { RescheduleRequestDoc } from './docs.js';
import { dataOf, refs, ts, type Reader } from './store.js';

/**
 * JOURNEY-16: a client's reschedule request is about one visit at one time. When that visit is canceled or moved (by
 * either side) the request is closed (`cancelled`), so neither her page ("Until {name} says yes, this time stays
 * yours") nor the app's inbox card outlives the visit, and an Accept cannot move the visit again.
 * Read inside the transaction before any write; close with the writes.
 */
export async function readOpenRequest(reader: Reader, db: Firestore, bookingId: string): Promise<DocumentReference | null> {
  const ref = refs(db).rescheduleRequest(bookingId);
  const request = dataOf<RescheduleRequestDoc>(await reader.doc(ref));
  return request?.status === 'pending' ? ref : null;
}

export function closeOpenRequest(tx: Transaction, ref: DocumentReference | null, now: number): void {
  if (ref) tx.update(ref, { status: 'cancelled', respondedAt: ts(now) } satisfies Partial<RescheduleRequestDoc>);
}
