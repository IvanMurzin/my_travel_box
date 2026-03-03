import { HttpError } from './errors.ts';

export function requireSecret(req: Request, envSecret: string): void {
  const providedSecret = req.headers.get('x-refresh-secret') ?? '';

  if (envSecret.isEmpty || providedSecret != envSecret) {
    throw new HttpError(401, 'unauthorized', 'Invalid secret');
  }
}
