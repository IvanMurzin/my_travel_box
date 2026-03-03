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

    const tripId = requireStringField(body.tripId, 'tripId').trim();
    if (tripId.length == 0) {
      throw new HttpError(422, 'validation', 'tripId is required');
    }

    const rawName = optionalStringField(body.name, 'name');
    const rawCurrency = optionalStringField(
      body.baseCurrencyCode,
      'baseCurrencyCode',
    );
    const rawTimezone = optionalStringField(body.timezone, 'timezone');
    const startsAt = optionalDateField(body.startsAt, 'startsAt');
    const endsAt = optionalDateField(body.endsAt, 'endsAt');
    const rawDescription = optionalStringField(body.description, 'description');

    let name: string | null = null;
    if (rawName != null) {
      name = rawName.trim();
      if (name.length < 1 || name.length > 64) {
        throw new HttpError(422, 'validation', 'Name must be 1-64 characters');
      }
    }

    let baseCurrencyCode: string | null = null;
    if (rawCurrency != null) {
      baseCurrencyCode = rawCurrency.trim().toUpperCase();
      if (!/^[A-Z]{3}$/.test(baseCurrencyCode)) {
        throw new HttpError(422, 'validation', 'baseCurrencyCode must be 3 letters');
      }
    }

    let timezone: string | null = null;
    if (rawTimezone != null) {
      timezone = rawTimezone.trim();
      if (timezone.length < 1) {
        throw new HttpError(422, 'validation', 'timezone is invalid');
      }
    }

    if (
      startsAt != null &&
      endsAt != null &&
      Date.parse(endsAt) < Date.parse(startsAt)
    ) {
      throw new HttpError(422, 'validation', 'endsAt must be after startsAt');
    }

    const description = rawDescription == null
      ? null
      : (rawDescription.trim().length == 0 ? '' : rawDescription.trim());

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_trips_update', {
      p_user_id: userId,
      p_trip_id: tripId,
      p_name: name,
      p_base_currency_code: baseCurrencyCode,
      p_starts_at: startsAt,
      p_ends_at: endsAt,
      p_description: description,
      p_timezone: timezone,
    });

    if (error != null) {
      throw mapTripsRpcError(error.message);
    }

    if (data == null || typeof data !== 'object' || Array.isArray(data)) {
      throw new HttpError(500, 'server_error', 'Invalid trips update response');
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
