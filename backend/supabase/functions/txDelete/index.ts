import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';
import { requireObjectBody, requireStringField } from '../_shared/trips.ts';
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

    const txId = requireStringField(body.txId, 'txId').trim();
    if (txId.length === 0) {
      throw new HttpError(422, 'validation', 'txId is required');
    }

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_tx_delete', {
      p_user_id: userId,
      p_trip_id: tripId,
      p_tx_id: txId,
    });

    if (error != null) {
      throw mapTransactionsRpcError(error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server_error', 'Invalid tx delete response');
    }

    const payload = data as Record<string, unknown>;
    if (payload.ok !== true) {
      throw new HttpError(500, 'server_error', 'Invalid tx delete payload');
    }

    const tripTotal = payload.trip_total ?? payload.tripTotal;
    if (tripTotal == null || typeof tripTotal !== 'object' || Array.isArray(tripTotal)) {
      throw new HttpError(500, 'server_error', 'Invalid tx delete trip total');
    }

    return Response.json(ok({ ok: true, tripTotal }, { requestId }), {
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
