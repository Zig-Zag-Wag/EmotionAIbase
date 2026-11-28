import { handleRequest } from './core/router';
import type { Env } from './core/types';

/**
 * Cloudflare Workers entrypoint. All handlers use Web-standard Request/
 * Response so the same core code runs locally under Fastify and at the edge.
 */
export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    return handleRequest(request, env);
  },
};
