import { GatewayError } from '../core/errors';
import { passThrough, readJson, resolveProviderKey, upstreamBase } from '../core/provider';
import type { Env } from '../core/types';

/**
 * OpenAI-compatible chat proxy. Supports SSE streaming by forwarding the
 * upstream body untouched. The foundation's ReplyGeneratorPort can point at
 * this endpoint instead of calling a vendor directly.
 */
export async function proxyChat(request: Request, env: Env): Promise<Response> {
  const body = await readJson(request);
  const key = resolveProviderKey(request, env, 'LLM');
  const base = upstreamBase(env, 'LLM');

  // Whitelist common fields; never forward gateway-specific headers upstream.
  const payload: Record<string, unknown> = {
    model: body.model ?? env.LLM_MODEL ?? 'gpt-4o-mini',
    messages: body.messages,
    stream: body.stream ?? false,
  };
  for (const field of [
    'temperature',
    'top_p',
    'max_tokens',
    'tools',
    'tool_choice',
    'stop',
    'presence_penalty',
    'frequency_penalty',
  ]) {
    if (body[field] !== undefined) payload[field] = body[field];
  }

  if (!Array.isArray(payload.messages)) {
    throw new GatewayError('INVALID_REQUEST', 400, 'messages must be an array');
  }

  let upstream: Response;
  try {
    upstream = await fetch(`${base}/chat/completions`, {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        authorization: `Bearer ${key}`,
      },
      body: JSON.stringify(payload),
    });
  } catch {
    throw new GatewayError('PROVIDER_ERROR', 502, 'LLM provider is unreachable');
  }

  return passThrough(upstream);
}
