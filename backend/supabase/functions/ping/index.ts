import { ok, fail } from '../_shared/envelope.ts';
import { mapError } from '../_shared/errors.ts';

Deno.serve((_req) => {
  const requestId = crypto.randomUUID();

  try {
    return Response.json(ok({ pong: true }, { requestId }), {
      status: 200,
      headers: { 'content-type': 'application/json' },
    });
  } catch (error) {
    const mapped = mapError(error);

    return Response.json(fail(mapped.code, mapped.message, { requestId }), {
      status: mapped.status,
      headers: { 'content-type': 'application/json' },
    });
  }
});
