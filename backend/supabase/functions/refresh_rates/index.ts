import { fail, ok } from '../_shared/envelope.ts';
import { mapError } from '../_shared/errors.ts';
import { requireSecret } from '../_shared/secret.ts';

Deno.serve((req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const secret = Deno.env.get('REFRESH_RATES_SECRET') ?? '';
    requireSecret(req, secret);

    return Response.json(ok({ accepted: true }, { requestId }), {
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
