import { HttpsError, onCall } from 'firebase-functions/v2/https';
import type { CallableRequest, CallableFunction } from 'firebase-functions/v2/https';

import { createDeps } from '../app/createDeps.js';
import type { Deps } from '../app/Deps.js';
import type { AnyUseCase } from '../app/UseCase.js';
import { FUNCTIONS_REGION } from '../config/region.js';
import { FUNCTION_SECRETS } from '../config/params.js';
import { clientIpFrom } from '../lib/clientIp.js';
import { keyedHash } from '../lib/crypto.js';
import { ERROR_STATUS, isAppError } from '../lib/errors.js';
import type { ErrorCode, ErrorDetails } from '../lib/errors.js';
import { invokeUseCase } from './invoke.js';

/**
 * SEC-26: our own domain and the ONE Hosting site of our one project (`bello-hub`, D106: the default site of the project,
 * `firebase/firebase.json` names no other), with its preview channels (`bello-hub--<channel>-<hash>.web.app`). Exact ids,
 * not a prefix: any Firebase customer can create `bellohub-x.web.app`. Not an auth boundary (the callable checks the
 * token and the ID token), only who may call from a browser. The emulator accepts any origin.
 */
export const ALLOWED_ORIGINS: (string | RegExp)[] = [
  /^https:\/\/([a-z0-9-]+\.)*bellohub\.app$/,
  /^https:\/\/bello-hub(--[a-z0-9-]+)?\.web\.app$/,
  'https://bello-hub.firebaseapp.com'
];

export function toHttpsError(error: unknown): HttpsError {
  if (isAppError(error)) {
    const mapped = ERROR_STATUS[error.code];
    return new HttpsError(mapped.status as ConstructorParameters<typeof HttpsError>[0], error.code, error.details);
  }
  return new HttpsError('internal', 'INTERNAL');
}

const shapesLogged = new Set<string>();

/**
 * SV-05 (TRUSTED_PROXY_HOPS, docs/agent-notes/backend-web-integration.md section 3): once per instance and per path
 * (through the Hosting /api rewrite or straight to the function), how many entries X-Forwarded-For carries. Only the
 * count is logged, never an address. After a dev deploy, one call from a browser through `/api/<name>` and one straight
 * to the function URL settle the value: if the Hosting path shows one entry more than the direct path, its client
 * address is the second from the end and `TRUSTED_PROXY_HOPS` should be 2.
 */
function logForwardedShape(deps: Deps, viaHosting: boolean, forwarded: string | string[] | undefined): void {
  const kind = viaHosting ? 'hosting' : 'direct';
  if (shapesLogged.has(kind)) return;
  shapesLogged.add(kind);
  const joined = Array.isArray(forwarded) ? forwarded.join(',') : (forwarded ?? '');
  const count = joined.split(',').filter((entry) => entry.trim().length > 0).length;
  deps.log.info('proxy.forwardedFor', { kind, count });
}

/** The caller's IP, hashed with the pepper: used for rate limits and never stored or logged in the clear. */
export function ipHashOf(deps: Deps, request: CallableRequest): string {
  const forwarded = request.rawRequest.headers['x-forwarded-for'];
  logForwardedShape(deps, request.rawRequest.headers['x-forwarded-host'] !== undefined, forwarded);
  const ip = clientIpFrom(
    Array.isArray(forwarded) ? forwarded.join(',') : forwarded,
    request.rawRequest.socket.remoteAddress,
    deps.settings.trustedProxyHops
  );
  return keyedHash(deps.pepper, 'ip', ip);
}

/**
 * Exposes a use case as a callable function (Firebase protocol over HTTPS; Auth and App Check tokens are verified by the
 * platform). App Check ENFORCEMENT is decided at run time by `invokeUseCase` from the `ENFORCE_APP_CHECK` parameter:
 * the SDK's own `enforceAppCheck` option reads a parameter while the functions are being defined, which warns on every
 * function and cannot be changed without a redeploy.
 */
export function defineCallable(useCase: AnyUseCase, options: { timeoutSeconds?: number; memory?: '256MiB' | '512MiB' } = {}): CallableFunction<unknown, Promise<unknown>> {
  return onCall(
    {
      region: FUNCTIONS_REGION,
      cors: ALLOWED_ORIGINS,
      secrets: FUNCTION_SECRETS,
      memory: options.memory ?? '256MiB',
      timeoutSeconds: options.timeoutSeconds ?? 60,
      maxInstances: 20
    },
    async (request) => {
      const deps = createDeps();
      try {
        return await invokeUseCase(deps, useCase, {
          data: request.data,
          uid: request.auth?.uid,
          authPhone: typeof request.auth?.token.phone_number === 'string' ? request.auth.token.phone_number : undefined,
          // SEC-07: `auth_time` is in seconds and says when she signed in, not when the token was refreshed.
          authTime: typeof request.auth?.token.auth_time === 'number' ? request.auth.token.auth_time * 1000 : undefined,
          signInProvider: request.auth?.token.firebase.sign_in_provider,
          appCheck: request.app !== undefined,
          ipHash: ipHashOf(deps, request)
        });
      } catch (error) {
        throw toHttpsError(error);
      }
    }
  );
}

export type { ErrorCode, ErrorDetails };
