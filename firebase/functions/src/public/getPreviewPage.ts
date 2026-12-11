import { defineUseCase } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/public.js';
import { SMS_CALLING_CODES } from '../config/smsRegions.js';
import { findPreviewByToken, previewTokenHash } from '../lib/pagePreview.js';
import { profileView } from '../lib/profileView.js';
import { consumeRates } from '../lib/rateLimit.js';
import { ms } from '../lib/store.js';

/**
 * D280 (BB11): her draft page behind a preview token, in the shape of `getPublicPage`. Only her page: no client, no
 * booking, no health form's questions. Unknown, replaced or expired tokens are `NOT_FOUND`.
 */
export const getPreviewPage = defineUseCase({
  name: 'getPreviewPage',
  access: 'token',
  ...contract.getPreviewPage,
  async handle(deps, input, ctx) {
    await consumeRates(deps, [
      { scope: 'tokenCalls', subject: previewTokenHash(input.token), rate: RATE.tokenCallsToken },
      { scope: 'tokenIp', subject: ctx.ipHash, rate: RATE.tokenCallsIp }
    ]);
    const { doc } = await findPreviewByToken(deps.db, input.token, deps.now());
    return {
      profile: profileView(doc.profile),
      intakeAvailable: doc.intakeAvailable,
      features: { whatsAppAutomation: deps.settings.whatsAppAutomation, smsCallingCodes: [...SMS_CALLING_CODES] },
      serverTime: iso(deps.now()),
      preview: true as const,
      expiresAt: iso(ms(doc.expiresAt))
    };
  }
});
