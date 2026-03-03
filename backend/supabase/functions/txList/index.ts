import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';
import { requireObjectBody, requireStringField } from '../_shared/trips.ts';
import {
  decodeCursor,
  encodeCursor,
  mapTransactionsRpcError,
  optionalCursorField,
  optionalLimitField,
} from '../_shared/transactions.ts';

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const userId = await requireUser(req);
    const body = requireObjectBody(await req.json());

    const tripId = requireStringField(body.tripId, 'tripId').trim();
    if (tripId.length === 0) {
      throw new HttpError(422, 'validation', 'tripId is required');
    }

    const limitInput = optionalLimitField(body.limit, 'limit');
    const limit = limitInput == null ? 30 : Math.max(1, Math.min(100, limitInput));

    const cursorRaw = optionalCursorField(body.cursor);
    const cursor = cursorRaw == null ? null : decodeCursor(cursorRaw);

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_tx_list', {
      p_user_id: userId,
      p_trip_id: tripId,
      p_limit: limit,
      p_cursor_occurred_at: cursor?.occurredAt ?? null,
      p_cursor_id: cursor?.id ?? null,
    });

    if (error != null) {
      throw mapTransactionsRpcError(error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server', 'Invalid tx list response');
    }

    const payload = data as Record<string, unknown>;
    const items = payload.items;
    if (!Array.isArray(items)) {
      throw new HttpError(500, 'server', 'Invalid tx list items');
    }

    const nextOccurredAtRaw = payload.next_cursor_occurred_at;
    const nextIdRaw = payload.next_cursor_id;

    let nextCursor: string | null = null;
    if (nextOccurredAtRaw != null && nextIdRaw != null) {
      const nextOccurredAt = nextOccurredAtRaw.toString();
      const nextId = nextIdRaw.toString();
      if (nextOccurredAt.length > 0 && nextId.length > 0) {
        nextCursor = encodeCursor({ occurredAt: nextOccurredAt, id: nextId });
      }
    }

    return Response.json(
      ok({ items, nextCursor }, { requestId, nextCursor }),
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
