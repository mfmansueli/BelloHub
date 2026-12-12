import type { BatchResponse, Message } from 'firebase-admin/messaging';
import { getMessaging } from 'firebase-admin/messaging';

import { buildFcmMessage } from './fcmMessage.js';
import type { PushMessage, PushResult, PushSender, PushTarget } from './PushSender.js';

const INVALID_TOKEN_CODES = new Set(['messaging/registration-token-not-registered', 'messaging/invalid-registration-token']);

/** FCM's `sendEach` takes at most 500 messages a call (SEC-16). */
export const FCM_BATCH_LIMIT = 500;

/** FCM through the Admin SDK. Needs the APNs auth key uploaded by a human in the Firebase console (H4). */
export class FcmPushSender implements PushSender {
  /** `sendEach` is injectable so a test can count the batches without FCM. */
  constructor(private readonly sendEach: (messages: Message[]) => Promise<BatchResponse> = (messages) => getMessaging().sendEach(messages)) {}

  async send(targets: PushTarget[], message: PushMessage): Promise<PushResult> {
    const invalidTargetIds: string[] = [];
    for (let start = 0; start < targets.length; start += FCM_BATCH_LIMIT) {
      const batch = targets.slice(start, start + FCM_BATCH_LIMIT);
      const response = await this.sendEach(batch.map((target) => buildFcmMessage(target.fcmToken, message)));
      response.responses.forEach((result, index) => {
        const target = batch[index];
        if (!result.success && target && result.error && INVALID_TOKEN_CODES.has(result.error.code)) {
          invalidTargetIds.push(target.id);
        }
      });
    }
    return { invalidTargetIds };
  }
}
