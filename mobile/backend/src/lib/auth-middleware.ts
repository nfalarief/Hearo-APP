import { NextRequest } from "next/server";
import { verifyAccessToken, TokenPayload } from "./jwt";
import { errorResponse } from "./response";

export interface AuthenticatedRequest extends NextRequest {
  user?: TokenPayload;
}

export function getAuthUser(req: NextRequest): TokenPayload | null {
  const authHeader = req.headers.get("authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return null;
  }

  const token = authHeader.split(" ")[1];
  if (!token) return null;

  return verifyAccessToken(token);
}

export function requireAuth(req: NextRequest): { user: TokenPayload } | { errorResponse: ReturnType<typeof errorResponse> } {
  const user = getAuthUser(req);
  if (!user) {
    return {
      errorResponse: errorResponse("Unauthorized. Token tidak valid atau sudah kedaluwarsa.", 401),
    };
  }
  return { user };
}

