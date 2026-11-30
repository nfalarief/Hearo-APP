import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireAuth } from "@/lib/auth-middleware";
import { z } from "zod";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const submitScoreSchema = z.object({
  gameCode: z.string().min(1, "gameCode wajib diisi"),
  score: z.number().int().min(0, "Skor minimal 0"),
  accuracyPercentage: z.number().min(0).max(100).default(0),
});

export async function POST(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const body = await req.json();
    const validation = submitScoreSchema.safeParse(body);

    if (!validation.success) {
      return errorResponse("Data skor tidak valid", 422);
    }

    const { gameCode, score, accuracyPercentage } = validation.data;

    const game = await prisma.game.findUnique({
      where: { code: gameCode },
    });

    if (!game) {
      return errorResponse("Game tidak ditemukan.", 404);
    }

    const gameScore = await prisma.gameScore.create({
      data: {
        userId: auth.user.userId,
        gameId: game.id,
        score,
        accuracyPercentage,
      },
    });

    return successResponse(gameScore, "Skor game berhasil disimpan!", 201);
  } catch (error) {
    console.error("Submit Score Error:", error);
    return errorResponse("Gagal menyimpan skor game.", 500, error);
  }
}

