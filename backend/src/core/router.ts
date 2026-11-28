import { errorResponse, GatewayError, jsonResponse } from './errors';
import { preflight, withCors } from './cors';
import type { Env } from './types';
import { proxyChat } from '../providers/llm';
import { proxyAsr } from '../providers/asr';
import { proxyTts } from '../providers/tts';
import { mintRealtimeToken } from '../providers/realtime';

const VERSION = '0.1.0';

/** Validate the optional shared gateway token. */
function authorize(request: Request, env: Env): void {
  const expected = env.GATEWAY_TOKEN?.trim() ?? '';
  if (expected === '') return;
  if (request.headers.get('x-gateway-token') === expected) return;
  throw new GatewayError('UNAUTHORIZED', 401, 'Invalid or missing X-Gateway-Token');
}

/** Framework-agnostic request handler shared by Fastify and Workers. */
export async function handleRequest(request: Request, env: Env): Promise<Response> {
  if (request.method === 'OPTIONS') {
    return withCors(preflight(env), env, request);
  }

  try {
    authorize(request, env);
    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, '') || '/';

    let response: Response;
    if (path === '/health' && request.method === 'GET') {
      response = jsonResponse({
        ok: true,
        version: VERSION,
        configured: {
          llm: Boolean(env.LLM_API_KEY?.trim()),
          asr: Boolean(env.ASR_API_KEY?.trim()),
          tts: Boolean(env.TTS_API_KEY?.trim()),
          byok: String(env.ALLOW_BYOK ?? '').toLowerCase() === 'true',
        },
      });
    } else if (path === '/v1/chat' && request.method === 'POST') {
      response = await proxyChat(request, env);
    } else if (path === '/v1/asr' && request.method === 'POST') {
      response = await proxyAsr(request, env);
    } else if (path === '/v1/tts' && request.method === 'POST') {
      response = await proxyTts(request, env);
    } else if (path === '/v1/realtime/token' && request.method === 'POST') {
      response = await mintRealtimeToken(request, env);
    } else {
      throw new GatewayError('NOT_FOUND', 404, `Unknown endpoint: ${path}`);
    }

    return withCors(response, env, request);
  } catch (error) {
    return withCors(errorResponse(error), env, request);
  }
}
