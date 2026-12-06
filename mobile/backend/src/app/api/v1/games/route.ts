import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

// GET: Ambil daftar game dan leaderboard teratas
export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const gameCode = searchParams.get("gameCode");

    const games = await prisma.game.findMany({
      where: gameCode ? { code: gameCode } : {},
      include: {
        scores: {
          take: 10,
          orderBy: { score: "desc" },
          include: {
            user: {
              select: {
                id: true,
                fullName: true,
                username: true,
                profile: { select: { avatarUrl: true } },
              },
            },
          },
        },
      },
    });

    return successResponse(games, "Daftar game dan leaderboard berhasil diambil.");
  } catch (error) {
    console.error("Get Games Error:", error);
    return errorResponse("Gagal mengambil data game.", 500, error);
  }
}

