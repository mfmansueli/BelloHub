// What a failed send means (routes/form/sendOutcome.ts): "try again" only when trying again can work.

import { describe, expect, it } from 'vitest';

import { ApiError } from '../../src/api/errors';
import type { ApiErrorCode } from '../../src/api/types';
import { SealError } from '../../src/crypto/envelope';
import { sendOutcome } from '../../src/routes/form/sendOutcome';

const kindOf = (code: ApiErrorCode, link: 'booking' | 'form' = 'form'): string => {
  const outcome = sendOutcome(new ApiError(code), link);
  return outcome.kind === 'ended' ? outcome.end : outcome.kind;
};

describe('sendOutcome', () => {
  it('a link that ended is never a retry', () => {
    expect(kindOf('notFound')).toBe('gone');
    expect(kindOf('expired')).toBe('expired');
    expect(kindOf('cancelled')).toBe('cancelled');
    expect(kindOf('notFound', 'booking')).toBe('gone');
    expect(kindOf('expired', 'booking')).toBe('expired');
  });

  it('a cancelled visit ends a booking link; a form link has no visit', () => {
    expect(kindOf('notAllowed', 'booking')).toBe('notActive');
    expect(kindOf('notAllowed', 'form')).toBe('refused');
  });

  it.each(['network', 'timeout', 'unavailable', 'rateLimited', 'server'] as const)('%s can work later', (code) => {
    expect(kindOf(code)).toBe('retry');
  });

  it.each(['invalidInput', 'tooLarge', 'appCheck'] as const)('%s is refused every time', (code) => {
    expect(kindOf(code)).toBe('refused');
  });

  it('a key problem, a second answer and an unknown error keep their own words', () => {
    expect(kindOf('keyMismatch')).toBe('key');
    expect(kindOf('alreadyAnswered')).toBe('answered');
    expect(sendOutcome(new SealError('tooLarge'), 'form')).toEqual({ kind: 'key' });
    expect(sendOutcome(new TypeError('x'), 'form')).toMatchObject({ kind: 'retry', error: { code: 'network' } });
  });
});
