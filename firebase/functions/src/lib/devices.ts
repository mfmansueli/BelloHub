// Her devices (D345, SEC-16): one document per app install under `devices/{uid}/tokens`, the cap per account, the
// note a removed device leaves, and the sweep that keeps a token or an install in one account only.

import { FieldValue } from 'firebase-admin/firestore';

import type { Deps } from '../app/Deps.js';
import { MAX_DEVICES_PER_ACCOUNT, REMOVED_DEVICE_DAYS } from '../config/limits.js';
import type { DeviceDoc, KeyRequestDoc, RemovedDeviceDoc } from './docs.js';
import { C } from './docs.js';
import { AppError } from './errors.js';
import { ms, refs, ts } from './store.js';

/**
 * Which devices to drop so a new one fits under the cap: the ones seen longest ago (an iPhone she no longer has, almost
 * always). Pure, so the rule is tested without the emulator.
 */
export function devicesToEvict(others: readonly { id: string; lastSeenAt: number }[], max = MAX_DEVICES_PER_ACCOUNT): string[] {
  const excess = others.length - (max - 1);
  if (excess <= 0) return [];
  return [...others].sort((a, b) => a.lastSeenAt - b.lastSeenAt || a.id.localeCompare(b.id)).slice(0, excess).map((other) => other.id);
}

/** Whether she removed this install (D345) and its note still counts. */
export async function isRemovedDevice(deps: Deps, uid: string, deviceId: string): Promise<boolean> {
  const note = await refs(deps.db).removedDevice(uid, deviceId).get();
  return note.exists && ms((note.data() as RemovedDeviceDoc).expiresAt) > deps.now();
}

/** Throws DEVICE_REMOVED when she removed this install (D345). */
export async function refuseRemovedDevice(deps: Deps, uid: string, deviceId: string): Promise<void> {
  if (await isRemovedDevice(deps, uid, deviceId)) throw new AppError('DEVICE_REMOVED');
}

/** The device is one of hers, registered and not removed; otherwise FORBIDDEN (or DEVICE_REMOVED). */
export async function requireRegisteredDevice(deps: Deps, uid: string, deviceId: string): Promise<DeviceDoc> {
  await refuseRemovedDevice(deps, uid, deviceId);
  const snap = await refs(deps.db).device(uid, deviceId).get();
  if (!snap.exists) throw new AppError('FORBIDDEN');
  return snap.data() as DeviceDoc;
}

/**
 * Removes a device (D342, D345): its token stops getting pushes at once, and a note keeps its id for a year so that
 * install's next registration answers DEVICE_REMOVED; the app then signs out and drops its local copy (never deleting
 * items, which iCloud would mirror to her other devices; docs/plans/md-app-security-notes-2026-12.md item 1).
 * Its key requests close with it (MD security review, 2026-12-11): one she removes from her list while it waits can no
 * longer be approved, and an envelope already sealed to it is deleted before it is collected.
 */
export async function removeDeviceOf(deps: Deps, uid: string, deviceId: string): Promise<void> {
  const r = refs(deps.db);
  const now = deps.now();
  const batch = deps.db.batch();
  batch.delete(r.device(uid, deviceId));
  batch.set(r.removedDevice(uid, deviceId), {
    removedAt: ts(now),
    expiresAt: ts(now + REMOVED_DEVICE_DAYS * 86_400_000)
  } satisfies RemovedDeviceDoc);
  await batch.commit();
  // After the note, on its own: a request the cleanup job or a replacement deletes meanwhile must not undo the removal
  // (getKeyRequest reads the note too, so a request missed here still never hands its envelope to this device).
  // Equality on the owner only, like createKeyRequest: an account holds a handful at most.
  const requests = await r.keyRequests().where('ownerUid', '==', uid).get();
  const live = requests.docs.filter((request) => {
    const data = request.data() as KeyRequestDoc;
    return data.deviceId === deviceId && (data.status === 'pending' || data.envelope !== undefined);
  });
  await Promise.all(
    live.map((request) =>
      request.ref.update({ status: 'refused', envelope: FieldValue.delete() }).catch((error: unknown) => {
        if ((error as { code?: unknown }).code !== 5) throw error; // NOT_FOUND: already gone, which is the aim
      })
    )
  );
}

/**
 * One token, one install, one account (ENTRY-ACCOUNT-07, SEC-16): every other document that holds this token, or this
 * install's id, in this account or another, goes. After a sign-out that could not unregister (offline) and a sign-in to
 * another account, the previous account's pushes must not ring here; a token that rotated must not leave a twin behind.
 */
export async function sweepTwins(deps: Deps, keptPath: string, fcmToken: string, deviceId: string): Promise<number> {
  const group = deps.db.collectionGroup(C.tokens);
  const [byToken, byDevice] = await Promise.all([group.where('fcmToken', '==', fcmToken).get(), group.where('deviceId', '==', deviceId).get()]);
  const stale = new Map([...byToken.docs, ...byDevice.docs].filter((found) => found.ref.path !== keptPath).map((found) => [found.ref.path, found.ref]));
  await Promise.all([...stale.values()].map((ref) => ref.delete()));
  return stale.size;
}
