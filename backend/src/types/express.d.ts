import { Role } from '@prisma/client';

declare global {
  namespace Express {
    interface AuthUser {
      id: string;
      role: Role;
    }
    interface Request {
      user?: AuthUser;
    }
  }
}

export {};
