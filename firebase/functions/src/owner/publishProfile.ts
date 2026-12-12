import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE, SIZE } from '../config/limits.js';
import { instantMs, iso } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import type { PublicProfileInput } from '../contracts/profile.js';
import { ensureAccountExists } from '../lib/account.js';
import { writeAudit } from '../lib/audit.js';
import { inboxKeyId } from '../lib/crypto.js';
import type { AccountDoc, BusinessLocationDoc, IntakeFormDoc, PublicLocation, PublicProfileDoc, SlugDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { applyInboxKey, currentKey } from '../lib/keyring.js';
import { keyringUpdate } from '../lib/keyringUpdate.js';
import { consumeRate } from '../lib/rateLimit.js';
import { requireRecentSignIn } from '../lib/recentSignIn.js';
import { dataOf, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

const bytes = (value: unknown): number => Buffer.byteLength(JSON.stringify(value), 'utf8');

function assertUnique(values: readonly string[], field: string): void {
  if (new Set(values).size !== values.length) throw new AppError('INVALID_ARGUMENT', { fields: [field] });
}

/** Validates what the schema cannot: sizes, uniqueness, and that the inbox key id really is the hash of the key. */
export function validateProfile(profile: PublicProfileInput): void {
  if (bytes({ ...profile, intake: undefined }) > SIZE.profileBytes) {
    throw new AppError('PAYLOAD_TOO_LARGE', { maxBytes: SIZE.profileBytes });
  }
  if (profile.intake) {
    if (bytes(profile.intake.template) > SIZE.intakeTemplateBytes) {
      throw new AppError('PAYLOAD_TOO_LARGE', { maxBytes: SIZE.intakeTemplateBytes });
    }
  }
  // A page that takes bookings must offer something; an offline page may have no service left ("Take page offline" after
  // she deleted every service must still go through).
  if (profile.services.length === 0 && profile.booking.acceptingBookings) {
    throw new AppError('INVALID_ARGUMENT', { fields: ['profile.services'] });
  }
  assertUnique(profile.services.map((service) => service.id), 'profile.services');
  assertUnique(profile.addOns.map((addOn) => addOn.id), 'profile.addOns');
  // D183: a booking names an option by its id, so two options of one service never share one.
  for (const service of profile.services) assertUnique((service.options ?? []).map((option) => option.id), 'profile.services.options');
  assertUnique(profile.locales, 'profile.locales');
  if (inboxKeyId(profile.inboxKey.pub) !== profile.inboxKey.keyId) {
    throw new AppError('INVALID_ARGUMENT', { fields: ['profile.inboxKey'] });
  }
}

/**
 * The page document a profile becomes, exactly as `publishProfile` stores it: the health form and the address's
 * `visibility` left out, the address kept only when she shows it to everybody, the area she covers only where she visits
 * homes. The page preview (D280) stores the same document, so what she previews is what clients would read.
 */
export function pageDocOf(profile: PublicProfileInput, slugName: string, now: number): PublicProfileDoc {
  const { intake: _intake, location, serviceArea, ...page } = profile;
  // D116: the area she covers means something only where she visits homes.
  const covers = page.visitMode === 'clientHomes' || page.visitMode === 'both';
  const { booking } = page;
  const { pausedUntil, ...bookingRest } = booking;
  const { visibility, ...shown } = location ?? { visibility: 'confirmed' as const };
  const publicLocation = location && visibility === 'public' ? (shown as PublicLocation) : undefined;
  return {
    ...page,
    schemaVersion: 1,
    slug: slugName,
    booking: { ...bookingRest, ...(pausedUntil ? { pausedUntil: ts(instantMs(pausedUntil)) } : {}) },
    ...(covers && serviceArea !== undefined ? { serviceArea } : {}),
    ...(publicLocation ? { location: publicLocation } : {}),
    updatedAt: ts(now)
  };
}

/** Publishes the page clients see. A profile with no health form removes any previously published one. */
export const publishProfile = defineUseCase({
  name: 'publishProfile',
  access: 'owner',
  ...contract.publishProfile,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'publish', uid, RATE.publishOwner);
    const profile = input.profile;
    validateProfile(profile);
    await ensureAccountExists(deps, uid, ctx);
    const r = refs(deps.db);
    const now = deps.now();

    const slug = await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const account = dataOf<AccountDoc>(await reader.doc(r.account(uid)));
      const slugName = account?.slug;
      if (!account || !slugName) throw new AppError('NOT_FOUND');
      const claim = dataOf<SlugDoc>(await reader.doc(r.slug(slugName)));
      if (claim?.ownerUid !== uid) throw new AppError('FORBIDDEN');

      const { intake, location } = profile;
      const { visibility, ...shown } = location ?? { visibility: 'confirmed' as const };
      tx.set(r.profile(slugName), pageDocOf(profile, slugName, now));

      // The address lives in a function-only document whatever she chose; the public copy above only with `public`.
      if (location) {
        tx.set(r.businessLocation(uid), {
          ownerUid: uid,
          location: shown as PublicLocation,
          visibility,
          updatedAt: ts(now)
        } satisfies BusinessLocationDoc);
      } else {
        tx.delete(r.businessLocation(uid));
      }

      if (intake) {
        tx.set(r.intakeForm(uid), {
          ownerUid: uid,
          slug: slugName,
          formVersion: intake.formVersion,
          template: intake.template,
          updatedAt: ts(now)
        } satisfies IntakeFormDoc);
      } else {
        tx.delete(r.intakeForm(uid));
      }

      const applied = applyInboxKey(account.inboxKeyring, profile.inboxKey, now);
      // A key retired as compromised cannot come back through the profile either (D51).
      if ('failure' in applied) throw new AppError('INVALID_ARGUMENT', { fields: ['profile.inboxKey'] });
      if (applied.changed) {
        // SEC-07 (D347): another key made current through the profile is a key change like updateInboxKey; only the
        // first key of an account comes without a fresh sign-in.
        if (currentKey(account.inboxKeyring)) requireRecentSignIn(ctx, now);
        tx.update(r.account(uid), keyringUpdate(applied.keyring, now));
        writeAudit(tx, deps, { kind: 'inboxKeyChanged', uid, keyId: profile.inboxKey.keyId });
      }
      return slugName;
    });
    deps.log.info('profile.published', { uid });
    return { slug, updatedAt: iso(now) };
  }
});
