export class HttpError extends Error {
  constructor(
    public readonly status: number,
    public readonly code: string,
    message: string,
  ) {
    super(message);
  }
}

export type MappedError = {
  status: number;
  code: string;
  message: string;
};

const KNOWN_CODES = new Set([
  'unauthorized',
  'forbidden',
  'validation',
  'not_found',
  'server_error',
  'upstream_error',
  'invalid_secret',
]);

export function mapError(error: unknown): MappedError {
  if (error instanceof HttpError) {
    return {
      status: error.status,
      code: normalizeCode(error.code, error.status, error.message),
      message: error.message,
    };
  }

  if (error instanceof SyntaxError) {
    return {
      status: 422,
      code: 'validation',
      message: 'Invalid request payload',
    };
  }

  const message = error instanceof Error ? error.message : 'Unexpected error';

  return {
    status: 500,
    code: normalizeCode('server_error', 500, message),
    message,
  };
}

function normalizeCode(rawCode: string, status: number, message: string): string {
  const normalizedCode = rawCode.trim().toLowerCase();
  if (KNOWN_CODES.has(normalizedCode) && normalizedCode != 'server_error') {
    return normalizedCode;
  }

  const normalizedMessage = message.toLowerCase();

  if (
    normalizedMessage.includes('invalid_secret') ||
    normalizedMessage.includes('invalid secret')
  ) {
    return 'invalid_secret';
  }

  if (
    normalizedMessage.includes('upstream_error') ||
    normalizedMessage.includes('openexchangerates')
  ) {
    return 'upstream_error';
  }

  if (normalizedMessage.includes('unauthorized')) {
    return 'unauthorized';
  }

  if (normalizedMessage.includes('forbidden')) {
    return 'forbidden';
  }

  if (normalizedMessage.includes('validation')) {
    return 'validation';
  }

  if (
    normalizedMessage.includes('not_found') ||
    normalizedMessage.includes('not found')
  ) {
    return 'not_found';
  }

  if (status == 401) {
    return 'unauthorized';
  }

  if (status == 403) {
    return 'forbidden';
  }

  if (status == 404) {
    return 'not_found';
  }

  if (status == 422) {
    return 'validation';
  }

  if (status == 502) {
    return 'upstream_error';
  }

  return 'server_error';
}
