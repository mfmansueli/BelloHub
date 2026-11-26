import { defineUseCase } from '../app/UseCase.js';
import * as contract from '../contracts/owner.js';
import { AppError } from '../lib/errors.js';

/**
 * JOURNEY-04: her close of a link visit (API.md section 6.3). Wave 5 commits the contract first (CL-02) so the app and
 * the server are built against the same request in parallel; the rules of API.md 6.3 arrive with SV-01. Until then the
 * call answers TRY_AGAIN, which the app's queue reads as "the server is away" (`ServerError.unavailable`), so an action
 * sent before SV-01 is deployed waits in the queue instead of being dropped.
 */
export const closeBookingByOwner = defineUseCase({
  name: 'closeBookingByOwner',
  access: 'owner',
  ...contract.closeBookingByOwner,
  handle() {
    return Promise.reject(new AppError('TRY_AGAIN'));
  }
});
