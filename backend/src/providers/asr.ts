import { GatewayError } from '../core/errors';
import { passThrough, resolveProviderKey, upstreamBase } from '../core/provider';
import type { Env } from '../core/types';

/**
 * Speech-to-text proxy using an OpenAI-compatible /audio/transcriptions API.
 * Accepts multipart form data (file, model, language) and forwards it as-is.
 */
export async function proxyAsr(request: Request, env: Env): Promise<Response> {
  const key = resolveProviderKey(request, env, 'ASR');
  const base = upstreamBase(env, 'ASR');

  const contentType = request.headers.get('content-type') ?? '';
  if (!contentType.toLowerCase().includes('multipart/form-data')) {
    throw new GatewayError(
      'INVALID_REQUEST',
      400,
      'ASR requests must be multipart/form-data',
    );
  }

  const formData = await request.formData().catch(() => {
    throw new GatewayError('INVALID_REQUEST', 400, 'malformed multipart body');
  });

  if (!formData.has('file')) {
    throw new GatewayError('INVALID_REQUEST', 400, 'missing audio file field');
  }

  // Ensure a model is present without mutating the caller's other fields.
  if (!formData.has('model')) {
    formData.set('model', env.ASR_MODEL ?? 'whisper-1');
  }

  let upstream: Response;
  try {
    upstream = await fetch(`${base}/audio/transcriptions`, {
      method: 'POST',
      headers: { authorization: `Bearer ${key}` },
      body: formData,
    });
  } catch {
    throw new GatewayError('PROVIDER_ERROR', 502, 'ASR provider is unreachable');
  }

  return passThrough(upstream);
}
