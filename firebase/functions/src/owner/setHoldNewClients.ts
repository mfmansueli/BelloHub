import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { ensureAccountExists } from '../lib/account.js';
import { consumeRate } from '../lib/rateLimit.js';
import { refs, ts } from '../lib/store.js';

/**
 * Her iPhone says whether new clients who book online must wait for her (D61). Since D59 the plan is proven only on
 * the iPhone, so the iPhone decides and keeps this account flag in step: on when her free registrations are used and
 * she has no plan, off otherwise. `createBooking` then holds a NEW phone's booking as `pendingApproval`
 * (`freeRegistrationsUsed`); known clients are never held, and `respondBookingRequest` never refuses for the plan.
 *
 * On purpose this is an owner-written flag, not a server-owned field like `plan`: a modified app could leave it off,
 * exactly as it could skip the in-app gate (the D59 threat model). Setting the same value again changes nothing.
 */
export const setHoldNewClients = defineUseCase({
  name: 'setHoldNewClients',
  access: 'owner',
  ...contract.setHoldNewClients,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    // Kept even before she goes online, so her page holds new clients from its first booking.
    await ensureAccountExists(deps, uid, ctx);
    const now = ts(deps.now());
    await refs(deps.db).account(uid).update({ holdNewClients: input.hold, holdNewClientsAt: now, updatedAt: now });
    deps.log.info('account.holdNewClients', { uid, decision: input.hold ? 'hold' : 'open' });
    return { ok: true as const };
  }
});
