// L3 (docs/plans/multi-device-2026-12.md): how many of her devices deleting the account erases, for the confirmation.
// Pure, so the count is tested without the emulator.

import type { DeviceDoc } from './docs.js';

/**
 * The devices signed in to her account: one per push token the server keeps (`devices/{uid}/tokens`). A token is one
 * app install; one kept twice (a token moved between accounts while a write was retried) counts once, and an empty one
 * is not a device. Limit: an iPhone the app was deleted from still counts until a push to it fails and `notifyOwner`
 * forgets its token; `lastSeenAt` is written only when the token changes, so it cannot tell an idle iPhone from a gone one.
 */
export function connectedDeviceCount(devices: readonly Pick<DeviceDoc, 'fcmToken'>[]): number {
  return new Set(devices.map((device) => device.fcmToken.trim()).filter((token) => token.length > 0)).size;
}
