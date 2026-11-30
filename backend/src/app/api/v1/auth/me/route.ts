import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireAuth } from "@/lib/auth-middleware";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

export async function GET(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const user = await prisma.user.findUnique({
      where: { id: auth.user.userId },
      include: {
        profile: true,
        _count: {
          select: {
            progress: true,
            gameScores: true,
          },
        },
      },
    });

    if (!user) {
      return errorResponse("Pengguna tidak ditemukan", 404);
    }

    return successResponse({
      id: user.id,
      email: user.email,
      username: user.username,
      fullName: user.fullName,
      role: user.role,
      profile: user.profile,
      stats: {
        completedLessons: user._count.progress,
        gamesPlayed: user._count.gameScores,
      },
    });
  } catch (error) {
    console.error("Get Me Error:", error);
    return errorResponse("Gagal mengambil data profil", 500, error);
  }
}

