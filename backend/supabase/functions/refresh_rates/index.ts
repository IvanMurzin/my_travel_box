import { fail, ok } from '../_shared/envelope.ts';
import { HttpError, mapError } from '../_shared/errors.ts';
import { requireSecret } from '../_shared/secret.ts';
import { createServiceClient } from '../_shared/supabase.ts';

const POPULAR_CODES = [
  'USD',
  'EUR',
  'GBP',
  'CHF',
  'JPY',
  'CNY',
  'AUD',
  'CAD',
  'SEK',
  'NOK',
  'DKK',
  'PLN',
  'CZK',
  'HUF',
  'TRY',
  'RUB',
  'UAH',
  'GEL',
  'AED',
  'SAR',
  'INR',
  'KRW',
  'SGD',
  'HKD',
  'THB',
  'IDR',
  'VND',
  'PHP',
  'MYR',
  'MXN',
  'BRL',
  'ARS',
  'ZAR',
  'ILS',
];

const POPULAR_RANK_BY_CODE = new Map(
  POPULAR_CODES.map((code, index) => [code, index + 1]),
);

type CurrencyUpsertRow = {
  code: string;
  name: string;
  usd_rate_str: string;
  usd_rate_num: number;
  rank: number;
};

type RpcUpsertResponse = {
  ok?: unknown;
  count?: unknown;
};

type RpcError = {
  message: string;
};

Deno.serve(async (req) => {
  const requestId = req.headers.get('x-request-id') ?? crypto.randomUUID();

  try {
    const secret = Deno.env.get('REFRESH_RATES_SECRET') ?? '';
    requireSecret(req, secret);

    const appId = Deno.env.get('OPENEXCHANGERATES_APP_ID') ?? '';
    if (appId.length == 0) {
      throw new HttpError(500, 'server_error', 'Missing OPENEXCHANGERATES_APP_ID');
    }

    const latestUrl =
      `https://openexchangerates.org/api/latest.json?app_id=${encodeURIComponent(appId)}`;
    const currenciesUrl =
      `https://openexchangerates.org/api/currencies.json?app_id=${encodeURIComponent(appId)}`;

    const [latestData, currencyNameMap] = await Promise.all([
      fetchJson(latestUrl),
      fetchJson(currenciesUrl),
    ]);

    if (latestData == null || typeof latestData !== 'object' || Array.isArray(latestData)) {
      throw new HttpError(502, 'upstream_error', 'Invalid latest rates payload');
    }

    const latestRatesRaw = (latestData as Record<string, unknown>).rates;
    if (
      latestRatesRaw == null ||
      typeof latestRatesRaw !== 'object' ||
      Array.isArray(latestRatesRaw)
    ) {
      throw new HttpError(502, 'upstream_error', 'Missing rates in latest payload');
    }

    const ratesByCode = normalizeRates(latestRatesRaw);
    if (ratesByCode.size == 0) {
      throw new HttpError(502, 'upstream_error', 'No valid rates in latest payload');
    }

    const namesByCode = normalizeCurrencyNames(currencyNameMap);
    const rows = buildCurrencyRows(ratesByCode, namesByCode);

    const client = createServiceClient();
    const { data, error } = await client.rpc('rpc_upsert_currencies', {
      p_secret: secret,
      p_rows: rows,
    });

    if (error != null) {
      throw new HttpError(500, 'server_error', (error as RpcError).message);
    }

    const updated = parseUpdatedCount(data as RpcUpsertResponse | null);

    return Response.json(ok({ ok: true, updated }, { requestId }), {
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

async function fetchJson(url: string): Promise<unknown> {
  const response = await fetch(url);

  if (!response.ok) {
    throw new HttpError(
      502,
      'upstream_error',
      `OpenExchangeRates request failed with status ${response.status}`,
    );
  }

  return await response.json();
}

function normalizeCurrencyNames(raw: unknown): Map<string, string> {
  const result = new Map<string, string>();

  if (raw == null || typeof raw !== 'object' || Array.isArray(raw)) {
    return result;
  }

  for (const [rawCode, rawName] of Object.entries(raw as Record<string, unknown>)) {
    const code = rawCode.trim().toUpperCase();
    if (!isIsoCurrencyCode(code)) {
      continue;
    }

    const name = typeof rawName === 'string' ? rawName.trim() : '';
    result.set(code, name.length == 0 ? code : name);
  }

  return result;
}

function normalizeRates(raw: unknown): Map<string, number> {
  const result = new Map<string, number>();

  if (raw == null || typeof raw !== 'object' || Array.isArray(raw)) {
    return result;
  }

  for (const [rawCode, rawRate] of Object.entries(raw as Record<string, unknown>)) {
    const code = rawCode.trim().toUpperCase();
    if (!isIsoCurrencyCode(code)) {
      continue;
    }
    if (typeof rawRate !== 'number' || !Number.isFinite(rawRate) || rawRate <= 0) {
      continue;
    }
    result.set(code, rawRate);
  }

  return result;
}

function buildCurrencyRows(
  ratesByCode: Map<string, number>,
  namesByCode: Map<string, string>,
): CurrencyUpsertRow[] {
  const sortedCodes = [...ratesByCode.keys()].sort((left, right) =>
    left.localeCompare(right),
  );
  const otherCodes = sortedCodes.filter((code) => !POPULAR_RANK_BY_CODE.has(code));
  const otherRankByCode = new Map(
    otherCodes.map((code, index) => [code, 1000 + index]),
  );

  return sortedCodes.map((code) => {
    const rateFromApi = ratesByCode.get(code);
    if (rateFromApi == null) {
      throw new HttpError(500, 'server_error', `Rate missing for ${code}`);
    }

    const usdRateNum = 1 / rateFromApi;
    const rank = POPULAR_RANK_BY_CODE.get(code) ?? otherRankByCode.get(code);
    if (rank == null) {
      throw new HttpError(500, 'server_error', `Rank missing for ${code}`);
    }

    return {
      code,
      name: namesByCode.get(code) ?? code,
      usd_rate_num: usdRateNum,
      usd_rate_str: toDecimalString(usdRateNum),
      rank,
    };
  });
}

function parseUpdatedCount(data: RpcUpsertResponse | null): number {
  if (data == null || typeof data !== 'object') {
    throw new HttpError(500, 'server_error', 'Invalid rpc_upsert_currencies response');
  }

  const okValue = data.ok;
  if (okValue !== true) {
    throw new HttpError(500, 'server_error', 'rpc_upsert_currencies returned ok=false');
  }

  const countValue = data.count;
  if (typeof countValue === 'number' && Number.isFinite(countValue)) {
    return Math.max(0, Math.trunc(countValue));
  }

  if (typeof countValue === 'string') {
    const parsed = Number.parseInt(countValue, 10);
    if (Number.isFinite(parsed)) {
      return Math.max(0, parsed);
    }
  }

  throw new HttpError(500, 'server_error', 'rpc_upsert_currencies missing count');
}

function isIsoCurrencyCode(code: string): boolean {
  return /^[A-Z]{3}$/.test(code);
}

function toDecimalString(value: number): string {
  if (!Number.isFinite(value) || value <= 0) {
    throw new HttpError(500, 'server_error', 'Invalid usd_rate value');
  }

  const fixed = value.toFixed(18);
  const normalized = fixed.replace(/(\.\d*?[1-9])0+$/, '$1').replace(/\.0+$/, '');

  return normalized.length == 0 ? '0' : normalized;
}
