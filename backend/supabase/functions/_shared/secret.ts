import { HttpError } from './errors.ts';

export function requireSecret(req: Request, envSecret: string): void {
  const providedSecret = req.headers.get('x-refresh-secret') ?? '';

  if (envSecret.length == 0 || providedSecret != envSecret) {
    throw new HttpError(401, 'invalid_secret', 'Invalid secret');
  }
}
