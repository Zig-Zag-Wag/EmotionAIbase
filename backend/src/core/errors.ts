/** Stable error codes shared with the Flutter foundation's ErrorMapper. */
export type GatewayErrorCode =
  | 'PROVIDER_KEY_MISSING'
  | 'PROVIDER_ERROR'
  | 'INVALID_REQUEST'
  | 'UNAUTHORIZED'
  | 'RATE_LIMITED'
  | 'NOT_FOUND';

export class GatewayError extends Error {
  readonly code: GatewayErrorCode;
  readonly status: number;

  constructor(code: GatewayErrorCode, status: number, message: string) {
    super(message);
    this.name = 'GatewayError';
    this.code = code;
    this.status = status;
  }
}

export function errorResponse(error: unknown): Response {
  const gatewayError =
    error instanceof GatewayError
      ? error
      : new GatewayError('PROVIDER_ERROR', 502, 'Unexpected gateway failure');

  return jsonResponse(
    {
      error: {
        code: gatewayError.code,
        message: gatewayError.message,
      },
    },
    gatewayError.status,
  );
}

/** JSON response helper used by all handlers. */
export function jsonResponse(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });
}
