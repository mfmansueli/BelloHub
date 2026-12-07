// Whether one of her Pro features may be served now (D121, D188): her stored plan decides once the server can verify
// App Store purchases (`deps.appStore.configured`). Before that the app's own check (`FormsAccess.canSend`) is the
// only one, as for every other Pro feature, so the server does not refuse what it cannot know.

import type { Deps } from '../app/Deps.js';
import type { AccountDoc } from './docs.js';
import { isPlanActive } from './rules.js';
import { msOpt } from './store.js';

/**
 * Whether the server's own copy of her plan may refuse her own forms. D59 proves the plan on her iPhone and leaves the
 * App Store verifier unconfigured on purpose (createDeps), so every stored plan reads `none`: refusing on it would
 * lock every professional out of a feature she paid for. Until the verifier is switched on (H14), the app's gate
 * (`FormsAccess.canSend`) is the check, as for every other Pro feature; from then on the stored plan decides.
 */
export function serverKnowsPlan(deps: Deps): boolean {
  return deps.appStore.configured;
}

/** True when her plan is active, or when the server cannot know it yet. */
export function proAllowed(deps: Deps, account: Pick<AccountDoc, 'plan'> | undefined, now: number): boolean {
  if (!serverKnowsPlan(deps)) return true;
  return account !== undefined && isPlanActive({ state: account.plan.state, expiresAt: msOpt(account.plan.expiresAt) }, now);
}
