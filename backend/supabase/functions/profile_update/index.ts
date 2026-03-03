import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';

type ProfileUpdateBody = {
  name?: string | null;
};

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const userId = await requireUser(req);

    const rawBody = await req.json();
    if (rawBody == null || typeof rawBody !== 'object' || Array.isArray(rawBody)) {
      throw new HttpError(422, 'validation', 'Invalid request payload');
    }

    const body = rawBody as ProfileUpdateBody;

    let nextName: string | null = null;
    if (body.name !== undefined && body.name !== null) {
      if (typeof body.name !== 'string') {
        throw new HttpError(422, 'validation', 'Name must be a string');
      }

      nextName = body.name.trim();
      if (nextName.length < 1 || nextName.length > 64) {
        throw new HttpError(422, 'validation', 'Name must be 1-64 characters');
      }
    }

    const client = createServiceClient();

    const { data, error } = await client.rpc('rpc_profile_update', {
      p_user_id: userId,
      p_name: nextName,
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
