import Fastify from 'fastify';
import { runFastifyHandler } from './adapters/fastify';
import type { Env } from './core/types';

const env: Env = { ...process.env };
const port = Number.parseInt(process.env.PORT ?? '8787', 10);

const app = Fastify({ logger: false, trustProxy: true });

const handler = async (
  request: Parameters<typeof runFastifyHandler>[0],
  reply: Parameters<typeof runFastifyHandler>[1],
): Promise<void> => {
  await runFastifyHandler(request, reply, env);
};

// Keep Fastify's own parse errors in the same stable shape as gateway errors.
app.setErrorHandler((rawError, _request, reply) => {
  const error = rawError as { statusCode?: number; message?: string };
  const status = typeof error.statusCode === 'number' ? error.statusCode : 500;
  reply.status(status).send({
    error: {
      code: status === 400 ? 'INVALID_REQUEST' : 'PROVIDER_ERROR',
      message: error.message ?? 'Unexpected gateway failure',
    },
  });
});

app.get('/', handler);
app.all('/*', handler);

async function main(): Promise<void> {
  await app.listen({ port, host: '0.0.0.0' });
  // eslint-disable-next-line no-console
  console.log(`EmotionAIbase gateway listening on http://localhost:${port}`);
  // eslint-disable-next-line no-console
  console.log('Health check: GET /health');
}

const shutdown = async (): Promise<void> => {
  await app.close();
  process.exit(0);
};

process.on('SIGINT', () => void shutdown());
process.on('SIGTERM', () => void shutdown());

void main();
