import { GatewayError } from '../core/errors';
import { passThrough, readJson, resolveProviderKey, upstreamBase } from '../core/provider';
import type { Env } from '../core/types';

/**
 * Text-to-speech proxy using an OpenAI-compatible /audio/speech endpoint.
 * `voice` and `toneStyleId` map to the foundation's TimbrePort/TonePort
 * contract; toneStyleId is forwarded as an upstream model hint when present.
 */
export async function proxyTts(request: Request, env: Env): Promise<Response> {
  const body = await readJson(request);
  const key = resolveProviderKey(request, env, 'TTS');
  const base = upstreamBase(env, 'TTS');

  if (typeof body.input !== 'string' || body.input.trim() === '') {
    throw new GatewayError('INVALID_REQUEST', 400, 'input text is required');
  }

  const payload: Record<string, unknown> = {
    model: body.model ?? env.TTS_MODEL ?? 'gpt-4o-mini-tts',
    input: body.input,
    voice: body.voice ?? 'alloy',
    response_format: body.response_format ?? 'mp3',
  };

  if (typeof body.toneStyleId === 'string' && body.toneStyleId !== '') {
    payload.style = body.toneStyleId;
  }
  if (body.speed !== undefined) payload.speed = body.speed;

  let upstream: Response;
  try {
    upstream = await fetch(`${base}/audio/speech`, {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        authorization: `Bearer ${key}`,
      },
      body: JSON.stringify(payload),
    });
  } catch {
    throw new GatewayError('PROVIDER_ERROR', 502, 'TTS provider is unreachable');
  }

  return passThrough(upstream);
}
