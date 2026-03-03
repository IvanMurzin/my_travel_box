import { HttpError } from './errors.ts';
import { createAnonClient } from './supabase.ts';

export async function requireUser(req: Request): Promise<string> {
  const authHeader = req.headers.get('authorization') ?? '';

  if (!authHeader.toLowerCase().startsWith('bearer ')) {
    throw new HttpError(401, 'unauthorized', 'Missing bearer token');
  }

  const client = createAnonClient(authHeader);
  const { data, error } = await client.auth.getUser();

  if (error != null || data.user == null) {
    throw new HttpError(401, 'unauthorized', 'Invalid access token');
  }

  return data.user.id;
}
