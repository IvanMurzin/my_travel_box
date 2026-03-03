import { requireUser } from '../_shared/auth.ts';
import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { createServiceClient } from '../_shared/supabase.ts';
import {
  mapTripsRpcError,
  optionalDateField,
  optionalStringField,
  requireObjectBody,
  requireStringField,
} from '../_shared/trips.ts';

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const userId = await requireUser(req);
    const body = requireObjectBody(await req.json());

    const rawName = requireStringField(body.name, 'name').trim();
    if (rawName.length < 1 || rawName.length > 64) {
      throw new HttpError(422, 'validation', 'Name must be 1-64 characters');
    }

    const rawCurrency = requireStringField(
      body.baseCurrencyCode,
      'baseCurrencyCode',
    )
      .trim()
      .toUpperCase();
    if (!/^[A-Z]{3}$/.test(rawCurrency)) {
      throw new HttpError(422, 'validation', 'baseCurrencyCode must be 3 letters');
    }

    const rawTimezone = requireStringField(body.timezone, 'timezone').trim();
    if (rawTimezone.length < 1) {
      throw new HttpError(422, 'validation', 'timezone is required');
    }

    const startsAt = optionalDateField(body.startsAt, 'startsAt');
    const endsAt = optionalDateField(body.endsAt, 'endsAt');
    if (
      startsAt != null &&
      endsAt != null &&
      Date.parse(endsAt) < Date.parse(startsAt)
    ) {
      throw new HttpError(422, 'validation', 'endsAt must be after startsAt');
    }

    const rawDescription = optionalStringField(body.description, 'description');
    const description = rawDescription == null
      ? null
      : (rawDescription.trim().length == 0 ? null : rawDescription.trim());

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_trips_create', {
      p_user_id: userId,
      p_name: rawName,
      p_base_currency_code: rawCurrency,
      p_starts_at: startsAt,
      p_ends_at: endsAt,
      p_description: description,
      p_timezone: rawTimezone,
    });

    if (error != null) {
      throw mapTripsRpcError(error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server_error', 'Invalid trips create response');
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
