import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { upcomingConfirmedBookings } from '../lib/deletion.js';
import { consumeRate } from '../lib/rateLimit.js';

/**
 * ENTRY-04: what deleting the account would do to her clients, for the delete offer step: how many confirmed visits
 * still to come would be cancelled (each client is e-mailed by `deleteAccount`). Reads only; counts, no names.
 */
export const previewAccountDeletion = defineUseCase({
  name: 'previewAccountDeletion',
  access: 'owner',
  ...contract.previewAccountDeletion,
  async handle(deps, _input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    return { upcomingBookings: (await upcomingConfirmedBookings(deps, uid)).length };
  }
});
