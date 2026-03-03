export type Envelope<T> = {
  data: T | null;
  error: { code: string; message: string } | null;
  meta: Record<string, unknown> | null;
};

export function ok<T>(data: T, meta?: Record<string, unknown>): Envelope<T> {
  return {
    data,
    error: null,
    meta: meta ?? null,
  };
}

export function fail(
  code: string,
  message: string,
  meta?: Record<string, unknown>,
): Envelope<null> {
  return {
    data: null,
    error: { code, message },
    meta: meta ?? null,
  };
}
