import { GatewayError } from './errors';
import type { Env, ProviderKind } from './types';

const KEY_ENV: Record<ProviderKind, keyof Env> = {
  LLM: 'LLM_API_KEY',
  ASR: 'ASR_API_KEY',
  TTS: 'TTS_API_KEY',
};

const BASE_ENV: Record<ProviderKind, keyof Env> = {
  LLM: 'LLM_BASE_URL',
  ASR: 'ASR_BASE_URL',
  TTS: 'TTS_BASE_URL',
};

const DEFAULT_BASE: Record<ProviderKind, string> = {
  LLM: 'https://api.openai.com/v1',
  ASR: 'https://api.openai.com/v1',
  TTS: 'https://api.openai.com/v1',
};

/**
 * Resolve a provider key. Server secrets are preferred; BYOK header is used
 * only when ALLOW_BYOK=true and the caller supplies X-Provider-Key.
 * Keys are never logged or echoed back in responses.
 */
export function resolveProviderKey(
  request: Request,
  env: Env,
  kind: ProviderKind,
): string {
  const byokEnabled = String(env.ALLOW_BYOK ?? '').toLowerCase() === 'true';
  const headerKey = request.headers.get('x-provider-key')?.trim() ?? '';

  if (byokEnabled && headerKey !== '') {
    return headerKey;
  }

  const secret = env[KEY_ENV[kind]];
  if (typeof secret === 'string' && secret.trim() !== '') {
    return secret.trim();
  }

  throw new GatewayError(
    'PROVIDER_KEY_MISSING',
    503,
    `${kind} provider key is not configured on this gateway`,
  );
}

/** Resolve the upstream base URL for a provider family. */
export function upstreamBase(env: Env, kind: ProviderKind): string {
  const configured = env[BASE_ENV[kind]];
  const base = (typeof configured === 'string' && configured.trim() !== ''
    ? configured
    : DEFAULT_BASE[kind]
  ).replace(/\/+$/, '');
  return base;
}

/** Parse a JSON body with a consistent invalid-request error. */
export async function readJson(request: Request): Promise<Record<string, unknown>> {
  try {
    const value: unknown = await request.json();
    if (typeof value !== 'object' || value === null || Array.isArray(value)) {
      throw new Error('body must be a JSON object');
    }
    return value as Record<string, unknown>;
  } catch (error) {
    const message = error instanceof Error ? error.message : 'invalid JSON body';
    throw new GatewayError('INVALID_REQUEST', 400, message);
  }
}

/**
 * Forward an upstream response while streaming its body.
 * CORS headers are applied later by the router.
 */
export function passThrough(upstream: Response): Response {
  const headers = new Headers();
  const contentType = upstream.headers.get('content-type');
  if (contentType) headers.set('content-type', contentType);

  const contentEncoding = upstream.headers.get('content-encoding');
  if (contentEncoding) headers.set('content-encoding', contentEncoding);

  const requestId = upstream.headers.get('x-request-id');
  if (requestId) headers.set('x-upstream-request-id', requestId);

  return new Response(upstream.body, {
    status: upstream.status,
    statusText: upstream.statusText,
    headers,
  });
}

/** Map non-2xx upstream responses into stable gateway errors when needed. */
export function assertUpstreamOk(upstream: Response, kind: ProviderKind): void {
  if (upstream.ok) return;

  if (upstream.status === 401 || upstream.status === 403) {
    throw new GatewayError('PROVIDER_ERROR', 502, `${kind} provider rejected the key`);
  }
  if (upstream.status === 429) {
    throw new GatewayError('RATE_LIMITED', 429, `${kind} provider rate limit reached`);
  }
}
