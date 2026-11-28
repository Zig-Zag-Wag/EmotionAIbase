import type { Env } from './types';

const DEFAULT_HEADERS: Record<string, string> = {
  'access-control-allow-methods': 'GET, POST, OPTIONS',
  'access-control-allow-headers':
    'content-type, authorization, x-provider-key, x-gateway-token',
  'access-control-max-age': '86400',
};

/** Resolve the allowed origin from env. Empty or '*' allows all origins. */
function allowedOrigin(env: Env): string {
  const configured = (env.ALLOWED_ORIGIN ?? '*').trim();
  return configured === '' ? '*' : configured;
}

/** Apply CORS headers to any response. Never echoes untrusted Origin directly. */
export function withCors(response: Response, env: Env, request?: Request): Response {
  const headers = new Headers(response.headers);
  const origin = allowedOrigin(env);

  if (origin === '*') {
    headers.set('access-control-allow-origin', '*');
  } else if (request && request.headers.get('origin') === origin) {
    headers.set('access-control-allow-origin', origin);
    headers.set('vary', 'Origin');
  }

  for (const [key, value] of Object.entries(DEFAULT_HEADERS)) {
    if (!headers.has(key)) headers.set(key, value);
  }

  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}

/** Handle CORS preflight requests. */
export function preflight(env: Env): Response {
  return new Response(null, {
    status: 204,
    headers: {
      ...DEFAULT_HEADERS,
      'access-control-allow-origin': allowedOrigin(env),
    },
  });
}
