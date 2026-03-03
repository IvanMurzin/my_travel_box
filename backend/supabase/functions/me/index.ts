import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const userId = await requireUser(req);
    const client = createServiceClient();

    const { data, error } = await client.rpc('rpc_me', {
      p_user_id: userId,
    });

    if (error != null) {
      throw new HttpError(500, 'server_error', error.message);
    }

    if (data == null || typeof data !== 'object') {
      throw new HttpError(500, 'server_error', 'Invalid profile response');
    }

    return Response.json(
      ok({ profile: data as Record<string, unknown> }, { requestId }),
      {
        status: 200,
        headers: { 'content-type': 'application/json' },
      },
    );
  } catch (error) {
    const mapped = mapError(error);

    return Response.json(fail(mapped.code, mapped.message, { requestId }), {
      status: mapped.status,
      headers: { 'content-type': 'application/json' },
    });
  }
});
