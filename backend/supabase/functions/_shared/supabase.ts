import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.57.4';

export function createServiceClient() {
  const url = Deno.env.get('SUPABASE_URL') ?? '';
  const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';

  if (url.length == 0 || key.length == 0) {
    throw new Error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY');
  }

  return createClient(url, key);
}

export function createAnonClient(authHeader?: string) {
  const url = Deno.env.get('SUPABASE_URL') ?? '';
  const key = Deno.env.get('SUPABASE_ANON_KEY') ?? '';

  if (url.length == 0 || key.length == 0) {
    throw new Error('Missing SUPABASE_URL or SUPABASE_ANON_KEY');
  }

  return createClient(url, key, {
    global: {
      headers: {
        Authorization: authHeader ?? '',
      },
    },
  });
}
