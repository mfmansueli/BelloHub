import { describe, expect, it } from 'vitest';

import { connectedDeviceCount } from '../../src/lib/connectedDevices.js';

describe('connectedDeviceCount (L3)', () => {
  it('counts one device per push token', () => {
    expect(connectedDeviceCount([{ fcmToken: 'token-iphone-15-pro' }, { fcmToken: 'token-iphone-18-pro-max' }])).toBe(2);
  });

  it('is zero without a token', () => {
    expect(connectedDeviceCount([])).toBe(0);
  });

  it('counts a token kept twice once, and an empty token not at all', () => {
    expect(connectedDeviceCount([{ fcmToken: 'token-a' }, { fcmToken: 'token-a ' }, { fcmToken: '  ' }])).toBe(1);
  });
});
