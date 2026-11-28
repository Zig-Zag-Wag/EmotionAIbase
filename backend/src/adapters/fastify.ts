import { Readable } from 'node:stream';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { handleRequest } from '../core/router';
import type { Env } from '../core/types';

/** Convert a Node/Fastify request into a Web Request for the shared core. */
function toWebRequest(request: FastifyRequest): Request {
  const host = request.headers.host ?? 'localhost';
  const url = `http://${host}${request.url}`;
  const headers = new Headers();

  for (const [name, value] of Object.entries(request.headers)) {
    if (value === undefined) continue;
    if (Array.isArray(value)) {
      for (const item of value) headers.append(name, item);
    } else {
      headers.set(name, value);
    }
  }

  const method = request.method.toUpperCase();
  const init: RequestInit & { duplex?: string } = { method, headers };
  if (method !== 'GET' && method !== 'HEAD') {
    const contentType = String(request.headers['content-type'] ?? '').toLowerCase();
    // Fastify parses application/json before our handler, which consumes the
    // raw stream. Re-serialize the parsed body instead of reusing a locked stream.
    if (contentType.includes('application/json') && request.body !== undefined) {
      init.body = JSON.stringify(request.body);
    } else {
      init.body = Readable.toWeb(request.raw as Readable) as unknown as BodyInit;
      init.duplex = 'half';
    }
  }

  return new Request(url, init);
}

/** Run the shared handler and stream a Web Response back through Fastify. */
export async function runFastifyHandler(
  request: FastifyRequest,
  reply: FastifyReply,
  env: Env,
): Promise<void> {
  const response = await handleRequest(toWebRequest(request), env);

  reply.status(response.status);
  response.headers.forEach((value, name) => {
    reply.header(name, value);
  });

  if (!response.body) {
    await reply.send();
    return;
  }

  const nodeStream = Readable.fromWeb(
    response.body as unknown as import('node:stream/web').ReadableStream,
  );
  await reply.send(nodeStream);
}
