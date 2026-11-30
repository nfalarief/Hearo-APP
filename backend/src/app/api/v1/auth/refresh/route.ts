import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { verifyRefreshToken, generateAccessToken, generateRefreshToken } from "@/lib/jwt";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const refreshSchema = z.object({
  refreshToken: z.string().min(1, "Refresh token wajib disertakan"),
});

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const validation = refreshSchema.safeParse(body);

    if (!validation.success) {
      return errorResponse("Refresh token tidak valid", 422);
    }

    const { refreshToken } = validation.data;
    const payload = verifyRefreshToken(refreshToken);

    if (!payload) {
      return errorResponse("Refresh token tidak valid atau sudah kedaluwarsa.", 401);
    }

    // Cari user
    const user = await prisma.user.findUnique({
      where: { id: payload.userId },
    });

    if (!user || !user.isActive) {
      return errorResponse("Pengguna tidak ditemukan atau tidak aktif", 401);
    }

    // Ambil refresh tokens aktif untuk user ini
    const storedTokens = await prisma.refreshToken.findMany({
      where: {
        userId: user.id,
        isRevoked: false,
        expiresAt: { gt: new Date() },
      },
    });

    let matchedTokenId: string | null = null;
    for (const t of storedTokens) {
      const match = await bcrypt.compare(refreshToken, t.tokenHash);
      if (match) {
        matchedTokenId = t.id;
        break;
      }
    }

    if (!matchedTokenId) {
      return errorResponse("Token telah dicabut atau tidak valid", 401);
    }

    // Buat token baru (token rotation)
    const newPayload = {
      userId: user.id,
      email: user.email,
      username: user.username,
      role: user.role,
    };

    const newAccessToken = generateAccessToken(newPayload);
    const newRefreshToken = generateRefreshToken(newPayload);

    // Revoke token lama
    await prisma.refreshToken.update({
      where: { id: matchedTokenId },
      data: { isRevoked: true },
    });

    // Simpan token baru
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30);
    const refreshTokenSalt = await bcrypt.genSalt(8);
    const tokenHash = await bcrypt.hash(newRefreshToken, refreshTokenSalt);

    await prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash,
        expiresAt,
      },
    });

    return successResponse({
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
    });
  } catch (error) {
    console.error("Refresh Error:", error);
    return errorResponse("Gagal memperbarui token", 500, error);
  }
}

