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

export function mapError(error: unknown): MappedError {
  if (error instanceof HttpError) {
    return {
      status: error.status,
      code: error.code,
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
    code: 'server',
    message,
  };
}
