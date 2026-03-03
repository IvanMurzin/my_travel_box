import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';
import {
  optionalDateField,
  requireObjectBody,
  requireStringField,
} from '../_shared/trips.ts';
import { mapTransactionsRpcError } from '../_shared/transactions.ts';

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const userId = await requireUser(req);
    const body = requireObjectBody(await req.json());

    const tripId = requireStringField(body.tripId, 'tripId').trim();
    if (tripId.length === 0) {
      throw new HttpError(422, 'validation', 'tripId is required');
    }

    const from = optionalDateField(body.from, 'from');
    const to = optionalDateField(body.to, 'to');
    if (from != null && to != null && Date.parse(from) > Date.parse(to)) {
      throw new HttpError(422, 'validation', 'from must be before to');
    }

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_tx_analytics', {
      p_user_id: userId,
      p_trip_id: tripId,
      p_from: from,
      p_to: to,
    });

    if (error != null) {
      throw mapTransactionsRpcError(error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server_error', 'Invalid tx analytics response');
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
