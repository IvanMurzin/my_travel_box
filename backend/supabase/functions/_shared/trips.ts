import { HttpError } from './errors.ts';

export function requireObjectBody(value: unknown): Record<string, unknown> {
  if (value == null || typeof value !== 'object' || Array.isArray(value)) {
    throw new HttpError(422, 'validation', 'Invalid request payload');
  }

  return value as Record<string, unknown>;
}

export function requireStringField(
  value: unknown,
  fieldName: string,
): string {
  if (typeof value !== 'string') {
    throw new HttpError(422, 'validation', `${fieldName} must be a string`);
  }

  return value;
}

export function optionalStringField(
  value: unknown,
  fieldName: string,
): string | null {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== 'string') {
    throw new HttpError(422, 'validation', `${fieldName} must be a string`);
  }

  return value;
}

export function optionalBoolField(
  value: unknown,
  fieldName: string,
): boolean | null {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== 'boolean') {
    throw new HttpError(422, 'validation', `${fieldName} must be a boolean`);
  }

  return value;
}

export function optionalDateField(
  value: unknown,
  fieldName: string,
): string | null {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== 'string') {
    throw new HttpError(422, 'validation', `${fieldName} must be a string`);
  }

  const parsed = Date.parse(value);
  if (Number.isNaN(parsed)) {
    throw new HttpError(422, 'validation', `${fieldName} is invalid`);
  }

  return new Date(parsed).toISOString();
}

export function mapTripsRpcError(message: string): HttpError {
  const normalized = message.toLowerCase();

  if (normalized.includes('forbidden')) {
    return new HttpError(403, 'forbidden', 'Forbidden');
  }
  if (normalized.includes('validation')) {
    return new HttpError(422, 'validation', 'Validation error');
  }
  if (normalized.includes('not_found') || normalized.includes('not found')) {
    return new HttpError(404, 'not_found', 'Not found');
  }

  return new HttpError(500, 'server_error', message);
}
