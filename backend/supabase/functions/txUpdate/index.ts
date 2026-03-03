import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';
import { requireObjectBody, requireStringField } from '../_shared/trips.ts';
import {
  mapTransactionsRpcError,
  optionalNullableStringField,
  requireBoolField,
  requireDateField,
  requireIntField,
  requirePositiveDecimalString,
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

    const txId = requireStringField(body.txId, 'txId').trim();
    if (txId.length === 0) {
      throw new HttpError(422, 'validation', 'txId is required');
    }

    const title = requireStringField(body.title, 'title').trim();
    if (title.length < 1 || title.length > 64) {
      throw new HttpError(422, 'validation', 'title must be 1-64 characters');
    }

    const amount = requirePositiveDecimalString(body.amount, 'amount');

    const currencyCode = requireStringField(body.currencyCode, 'currencyCode')
      .trim()
      .toUpperCase();
    if (!/^[A-Z]{3}$/.test(currencyCode)) {
      throw new HttpError(422, 'validation', 'currencyCode must be 3 letters');
    }

    const occurredAt = requireDateField(body.occurredAt, 'occurredAt');

    const categoryId = requireIntField(body.categoryId, 'categoryId');
    if (categoryId <= 0) {
      throw new HttpError(422, 'validation', 'categoryId is invalid');
    }

    const rawDescription = optionalNullableStringField(
      body.description,
      'description',
    );
    const description = rawDescription == null
      ? null
      : (rawDescription.trim().length === 0 ? null : rawDescription.trim());

    const rawAuthorUserId = optionalNullableStringField(
      body.authorUserId,
      'authorUserId',
    );
    const authorUserId = rawAuthorUserId == null
      ? null
      : (rawAuthorUserId.trim().length === 0 ? null : rawAuthorUserId.trim());

    const isShared = requireBoolField(body.isShared, 'isShared');

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_tx_update', {
      p_user_id: userId,
      p_trip_id: tripId,
      p_tx_id: txId,
      p_title: title,
      p_amount_str: amount,
      p_currency_code: currencyCode,
      p_occurred_at: occurredAt,
      p_category_id: categoryId,
      p_description: description,
      p_author_user_id: isShared ? null : authorUserId,
      p_is_shared: isShared,
    });

    if (error != null) {
      throw mapTransactionsRpcError(error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server_error', 'Invalid tx update response');
    }

    const payload = data as Record<string, unknown>;
    const transaction = payload.transaction;
    const tripTotal = payload.trip_total ?? payload.tripTotal;

    if (
      transaction == null ||
      typeof transaction !== 'object' ||
      Array.isArray(transaction)
    ) {
      throw new HttpError(500, 'server_error', 'Invalid tx update transaction');
    }

    if (tripTotal == null || typeof tripTotal !== 'object' || Array.isArray(tripTotal)) {
      throw new HttpError(500, 'server_error', 'Invalid tx update trip total');
    }

    return Response.json(ok({ transaction, tripTotal }, { requestId }), {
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
