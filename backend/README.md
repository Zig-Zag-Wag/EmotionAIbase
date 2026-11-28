# EmotionAIbase Gateway

Edge API gateway for the EmotionAIbase foundation. It lets the Flutter app's
`RemoteAdapters` call real LLM / ASR / TTS providers **without embedding vendor
keys in the mobile client**.

## Design: shared core, two runtimes

Fastify is a Node framework and cannot run directly on Cloudflare Workers, so
the code is split:

- `src/core/**` and `src/providers/**` use only Web-standard `Request` /
  `Response` / `fetch`. They are runtime-agnostic.
- `src/adapters/fastify.ts` converts Node requests to Web Requests and streams
  Web Responses back. Used for local development.
- `src/worker.ts` is the Cloudflare Workers entrypoint and calls the exact same
  `handleRequest` function.

No business logic is duplicated between local dev and edge deployment.

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/health` | Liveness + which provider keys are configured (booleans only) |
| POST | `/v1/chat` | OpenAI-compatible chat proxy; supports SSE streaming |
| POST | `/v1/asr` | Multipart audio → transcript (OpenAI-compatible transcriptions) |
| POST | `/v1/tts` | Text → audio bytes (OpenAI-compatible speech) |
| POST | `/v1/realtime/token` | Mint a short-lived realtime client secret; never returns the server key |
| OPTIONS | any | CORS preflight |

Error responses are stable: `{ "error": { "code": "...", "message": "..." } }`
with codes matching the foundation's `ErrorMapper` categories.

## Configuration

Copy `.dev.vars.example` to `.dev.vars` and fill in the keys you want to use.
On Workers, set the same names as secrets:

```bash
wrangler secret put LLM_API_KEY
wrangler secret put ASR_API_KEY
wrangler secret put TTS_API_KEY
```

| Variable | Meaning |
|---|---|
| `LLM_BASE_URL` / `LLM_API_KEY` / `LLM_MODEL` | Chat + realtime token provider |
| `ASR_BASE_URL` / `ASR_API_KEY` / `ASR_MODEL` | Transcription provider |
| `TTS_BASE_URL` / `TTS_API_KEY` / `TTS_MODEL` | Speech provider |
| `REALTIME_MODEL` | Realtime session model |
| `ALLOWED_ORIGIN` | Comma-separated origins, or `*` (default) |
| `GATEWAY_TOKEN` | Optional shared secret required in `X-Gateway-Token` |
| `ALLOW_BYOK` | When `true`, accept `X-Provider-Key` instead of a server key |

Keys are never logged or echoed in responses.

## Local development

```bash
npm install
npm run dev      # Fastify on http://localhost:8787
npm test         # router tests (node:test via tsx)
npm run typecheck
```

Quick check:

```bash
curl http://localhost:8787/health
```

## Edge deployment

```bash
npm run deploy
npm run tail
```

`wrangler.toml` targets Workers with `nodejs_compat`; only Web-standard APIs are
used in the deployed path.

## Client integration

Point the foundation's `RemoteAdapters` at this gateway:

- `ReplyGeneratorPort` → `POST /v1/chat`
- `AudioInputPort` → `POST /v1/asr`
- `AudioOutputPort` → `POST /v1/tts`
- realtime transport → `POST /v1/realtime/token`

If the gateway or provider fails, the app keeps its existing contract: fall
back to `LocalAdapters` and continue the demo without a hard failure.
