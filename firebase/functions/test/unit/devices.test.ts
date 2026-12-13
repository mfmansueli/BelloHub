import type { BatchResponse, Message } from 'firebase-admin/messaging';
import { describe, expect, it } from 'vitest';

import { devicesToEvict } from '../../src/lib/devices.js';
import { FCM_BATCH_LIMIT, FcmPushSender } from '../../src/push/FcmPushSender.js';

// D345, SEC-16: the device cap and FCM's 500-message limit, without the emulator.

describe('devicesToEvict', () => {
  const others = (count: number) => Array.from({ length: count }, (_, index) => ({ id: `d${index}`, lastSeenAt: 1000 - index }));

  it('drops nothing while a new device fits under 10', () => {
    expect(devicesToEvict(others(9))).toEqual([]);
  });

  it('drops the device seen longest ago when the new one would be the 11th', () => {
    expect(devicesToEvict(others(10))).toEqual(['d9']);
    expect(devicesToEvict(others(12))).toEqual(['d11', 'd10', 'd9']);
  });
});

describe('FcmPushSender', () => {
  it('sends 500 messages per call at most and maps the invalid tokens back to their devices', async () => {
    const sizes: number[] = [];
    const sender = new FcmPushSender((messages: Message[]) => {
      sizes.push(messages.length);
      const responses = messages.map((message) =>
        'token' in message && message.token === 'gone'
          ? { success: false, error: { code: 'messaging/registration-token-not-registered' } }
          : { success: true }
      );
      return Promise.resolve({ responses, successCount: 0, failureCount: 0 } as unknown as BatchResponse);
    });
    const targets = Array.from({ length: 1001 }, (_, index) => ({ id: `t${index}`, fcmToken: index === 700 ? 'gone' : `tok-${index}` }));
    const result = await sender.send(targets, { kind: 'mailbox', id: 'x' });
    expect(sizes).toEqual([FCM_BATCH_LIMIT, FCM_BATCH_LIMIT, 1]);
    expect(result.invalidTargetIds).toEqual(['t700']);
  });

  it('makes no call for no device', async () => {
    let calls = 0;
    const sender = new FcmPushSender(() => {
      calls += 1;
      return Promise.resolve({ responses: [], successCount: 0, failureCount: 0 });
    });
    expect(await sender.send([], { kind: 'mailbox', id: 'x' })).toEqual({ invalidTargetIds: [] });
    expect(calls).toBe(0);
  });
});
