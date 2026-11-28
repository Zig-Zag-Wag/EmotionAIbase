import { GatewayError } from '../core/errors';
import { jsonResponse } from '../core/errors';
import { resolveProviderKey, upstreamBase } from '../core/provider';
import type { Env } from '../core/types';

/**
 * Mint short-lived client secrets for realtime voice APIs so the long-lived
 * provider key never reaches the mobile client. Requires an LLM key on the
 * gateway and a provider that implements /realtime/client_secrets.
 */
export async function mintRealtimeToken(request: Request, env: Env): Promise<Response> {
  // This endpoint always uses the server-side key, never a BYOK header.
  const key = env.LLM_API_KEY?.trim() ?? '';
  if (key === '') {
    throw new GatewayError(
      'PROVIDER_KEY_MISSING',
      503,
      'Realtime token minting requires a server-side LLM API key',
    );
  }
  void request; // reserved for future scope/expiry parameters

  const base = upstreamBase(env, 'LLM');
  const model = env.REALTIME_MODEL ?? 'gpt-4o-realtime-preview';

  let upstream: Response;
  try {
    upstream = await fetch(`${base}/realtime/client_secrets`, {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        authorization: `Bearer ${key}`,
      },
      body: JSON.stringify({ session: { type: 'realtime', model } }),
    });
  } catch {
    throw new GatewayError('PROVIDER_ERROR', 502, 'Realtime token service is unreachable');
  }

  if (!upstream.ok) {
    throw new GatewayError(
      'PROVIDER_ERROR',
      upstream.status === 429 ? 429 : 502,
      'Realtime token service rejected the request',
    );
  }

  const payload: unknown = await upstream.json().catch(() => null);
  if (payload === null || typeof payload !== 'object') {
    throw new GatewayError('PROVIDER_ERROR', 502, 'Malformed realtime token response');
  }
  return jsonResponse(payload);
}
