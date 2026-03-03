import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const userId = await requireUser(req);
    const client = createServiceClient();

    const { data, error } = await client.rpc('rpc_get_currencies', {
      p_user_id: userId,
    });

    if (error != null) {
      throw new HttpError(500, 'server_error', error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server_error', 'Invalid currencies response');
    }

    const items = (data as Record<string, unknown>).items;
    if (!Array.isArray(items)) {
      throw new HttpError(500, 'server_error', 'Missing currencies items');
    }

    return Response.json(ok({ items }, { requestId }), {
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
