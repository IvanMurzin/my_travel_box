import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';
import {
  mapTripsRpcError,
  requireObjectBody,
  requireStringField,
} from '../_shared/trips.ts';

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const userId = await requireUser(req);
    const body = requireObjectBody(await req.json());

    const code = requireStringField(body.code, 'code').trim().toUpperCase();
    if (code.length < 6 || code.length > 12) {
      throw new HttpError(422, 'validation', 'code must be 6-12 characters');
    }

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_trips_join_by_code', {
      p_user_id: userId,
      p_invite_code: code,
    });

    if (error != null) {
      throw mapTripsRpcError(error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server_error', 'Invalid trips join response');
    }

    return Response.json(ok(data as Record<string, unknown>, { requestId }), {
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
