import { HttpError } from './errors.ts';

export type TxCursor = {
  occurredAt: string;
  id: string;
};

export function requireBoolField(value: unknown, fieldName: string): boolean {
  if (typeof value !== 'boolean') {
    throw new HttpError(422, 'validation', `${fieldName} must be a boolean`);
  }

  return value;
}

export function requireDateField(value: unknown, fieldName: string): string {
  if (typeof value !== 'string') {
    throw new HttpError(422, 'validation', `${fieldName} must be a string`);
  }

  const parsed = Date.parse(value);
  if (Number.isNaN(parsed)) {
    throw new HttpError(422, 'validation', `${fieldName} is invalid`);
  }

  return new Date(parsed).toISOString();
}

export function requireIntField(value: unknown, fieldName: string): number {
  if (typeof value === 'number' && Number.isInteger(value)) {
    return value;
  }

  if (typeof value === 'string') {
    const parsed = Number.parseInt(value, 10);
    if (!Number.isNaN(parsed) && `${parsed}` === value.trim()) {
      return parsed;
    }
  }

  throw new HttpError(422, 'validation', `${fieldName} must be an integer`);
}

export function optionalLimitField(value: unknown, fieldName: string): number | null {
  if (value === undefined || value === null) {
    return null;
  }

  const limit = requireIntField(value, fieldName);
  if (limit <= 0) {
    throw new HttpError(422, 'validation', `${fieldName} must be greater than 0`);
  }

  return limit;
}

export function optionalIntField(value: unknown, fieldName: string): number | null {
  if (value === undefined || value === null) {
    return null;
  }

  return requireIntField(value, fieldName);
}

export function optionalNullableStringField(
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

export function optionalCursorField(value: unknown): string | null {
  if (value === undefined || value === null) {
    return null;
  }

  if (typeof value !== 'string') {
    throw new HttpError(422, 'validation', 'cursor must be a string');
  }

  const cursor = value.trim();
  if (cursor.length === 0) {
    return null;
  }

  return cursor;
}

export function requirePositiveDecimalString(
  value: unknown,
  fieldName: string,
): string {
  if (typeof value !== 'string') {
    throw new HttpError(422, 'validation', `${fieldName} must be a string`);
  }

  const normalized = value.trim();
  if (!/^[0-9]+(\.[0-9]+)?$/.test(normalized)) {
    throw new HttpError(422, 'validation', `${fieldName} must be a decimal string`);
  }

  if (Number.parseFloat(normalized) <= 0) {
    throw new HttpError(422, 'validation', `${fieldName} must be greater than 0`);
  }

  return normalized;
}

export function decodeCursor(cursor: string): TxCursor {
  try {
    const normalized = cursor.replace(/-/g, '+').replace(/_/g, '/');
    const padding = normalized.length % 4 === 0
      ? ''
      : '='.repeat(4 - (normalized.length % 4));
    const decoded = atob(`${normalized}${padding}`);
    const parsed = JSON.parse(decoded) as Record<string, unknown>;

    const occurredAt = parsed.occurredAt;
    const id = parsed.id;

    if (typeof occurredAt !== 'string' || Number.isNaN(Date.parse(occurredAt))) {
      throw new Error('invalid occurredAt');
    }
    if (typeof id !== 'string' || id.trim().length === 0) {
      throw new Error('invalid id');
    }

    return {
      occurredAt: new Date(Date.parse(occurredAt)).toISOString(),
      id: id.trim(),
    };
  } catch {
    throw new HttpError(422, 'validation', 'cursor is invalid');
  }
}

export function encodeCursor(cursor: TxCursor | null): string | null {
  if (cursor == null) {
    return null;
  }

  const raw = JSON.stringify({
    occurredAt: cursor.occurredAt,
    id: cursor.id,
  });

  return btoa(raw)
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/g, '');
}

export function mapTransactionsRpcError(message: string): HttpError {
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
