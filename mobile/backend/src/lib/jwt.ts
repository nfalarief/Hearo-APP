import jwt from "jsonwebtoken";

const JWT_SECRET = process.env.JWT_SECRET || "hearo_secret_access_token_key_change_in_production_2026";
const JWT_REFRESH_SECRET = process.env.JWT_REFRESH_SECRET || "hearo_secret_refresh_token_key_change_in_production_2026";

export interface TokenPayload {
  userId: string;
  email: string;
  username: string;
  role: string;
}

export function generateAccessToken(payload: TokenPayload): string {
  // 15 menit atau 1 jam untuk access token
  return jwt.sign(payload, JWT_SECRET, { expiresIn: "1h" });
}

export function generateRefreshToken(payload: TokenPayload): string {
  // 30 hari untuk refresh token
  return jwt.sign(payload, JWT_REFRESH_SECRET, { expiresIn: "30d" });
}

export function verifyAccessToken(token: string): TokenPayload | null {
  try {
    return jwt.verify(token, JWT_SECRET) as TokenPayload;
  } catch {
    return null;
  }
}

export function verifyRefreshToken(token: string): TokenPayload | null {
  try {
    return jwt.verify(token, JWT_REFRESH_SECRET) as TokenPayload;
  } catch {
    return null;
  }
}

