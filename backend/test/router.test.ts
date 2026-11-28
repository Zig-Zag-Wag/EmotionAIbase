import assert from 'node:assert/strict';
import { afterEach, describe, it } from 'node:test';
import { handleRequest } from '../src/core/router';
import type { Env } from '../src/core/types';

const originalFetch = globalThis.fetch;

afterEach(() => {
  globalThis.fetch = originalFetch;
});

function env(overrides: Partial<Env> = {}): Env {
  return { ALLOWED_ORIGIN: '*', ...overrides };
}

function jsonRequest(path: string, body: unknown, headers: Record<string, string> = {}) {
  return new Request(`https://gateway.example${path}`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...headers },
    body: JSON.stringify(body),
  });
}

describe('gateway router', () => {
  it('reports health without leaking key material', async () => {
    const response = await handleRequest(
      new Request('https://gateway.example/health'),
      env({ LLM_API_KEY: 'sk-secret' }),
    );
    assert.equal(response.status, 200);
    const body = (await response.json()) as { configured: Record<string, boolean> };
    assert.equal(body.configured.llm, true);
    assert.equal(body.configured.asr, false);
    assert.equal(JSON.stringify(body).includes('sk-secret'), false);
  });

  it('returns 404 with a stable error code for unknown endpoints', async () => {
    const response = await handleRequest(
      new Request('https://gateway.example/nope'),
      env(),
    );
    assert.equal(response.status, 404);
    const body = (await response.json()) as { error: { code: string } };
    assert.equal(body.error.code, 'NOT_FOUND');
  });

  it('handles CORS preflight', async () => {
    const response = await handleRequest(
      new Request('https://gateway.example/v1/chat', { method: 'OPTIONS' }),
      env(),
    );
    assert.equal(response.status, 204);
    assert.equal(response.headers.get('access-control-allow-origin'), '*');
  });

  it('rejects a missing gateway token when configured', async () => {
    const response = await handleRequest(
      new Request('https://gateway.example/health'),
      env({ GATEWAY_TOKEN: 'expected' }),
    );
    assert.equal(response.status, 401);
    const body = (await response.json()) as { error: { code: string } };
    assert.equal(body.error.code, 'UNAUTHORIZED');
  });

  it('reports a missing provider key without calling upstream', async () => {
    const response = await handleRequest(
      jsonRequest('/v1/chat', { messages: [] }),
      env(),
    );
    assert.equal(response.status, 503);
    const body = (await response.json()) as { error: { code: string } };
    assert.equal(body.error.code, 'PROVIDER_KEY_MISSING');
  });

  it('proxies chat requests and streams the upstream body', async () => {
    const seenHeaders: Record<string, string> = {};
    globalThis.fetch = (async (_input: RequestInfo | URL, init?: RequestInit) => {
      const headers = new Headers(init?.headers);
      headers.forEach((value, key) => {
        seenHeaders[key] = value;
      });
      return new Response('data: {"choices":[]}\n\n', {
        status: 200,
        headers: { 'content-type': 'text/event-stream' },
      });
    }) as typeof fetch;

    const response = await handleRequest(
      jsonRequest('/v1/chat', {
        messages: [{ role: 'user', content: 'hi' }],
        stream: true,
      }),
      env({ LLM_API_KEY: 'sk-test', LLM_BASE_URL: 'https://llm.example/v1/' }),
    );

    assert.equal(response.status, 200);
    assert.equal(response.headers.get('content-type'), 'text/event-stream');
    assert.equal(await response.text(), 'data: {"choices":[]}\n\n');
    assert.equal(seenHeaders['authorization'], 'Bearer sk-test');
  });

  it('accepts a BYOK header only when explicitly enabled', async () => {
    let usedHeaderKey = false;
    globalThis.fetch = (async (_input: RequestInfo | URL, init?: RequestInit) => {
      const headers = new Headers(init?.headers);
      usedHeaderKey = headers.get('authorization') === 'Bearer sk-byok';
      return new Response('{"ok":true}', {
        status: 200,
        headers: { 'content-type': 'application/json' },
      });
    }) as typeof fetch;

    const response = await handleRequest(
      jsonRequest(
        '/v1/chat',
        { messages: [{ role: 'user', content: 'hi' }] },
        { 'x-provider-key': 'sk-byok' },
      ),
      env({ ALLOW_BYOK: 'true' }),
    );

    assert.equal(response.status, 200);
    assert.equal(usedHeaderKey, true);
  });
});
