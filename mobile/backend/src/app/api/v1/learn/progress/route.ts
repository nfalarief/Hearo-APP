import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireAuth } from "@/lib/auth-middleware";
import { z } from "zod";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const progressSchema = z.object({
  lessonId: z.string().min(1, "lessonId wajib diisi"),
  isCompleted: z.boolean().default(true),
});

export async function POST(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const body = await req.json();
    const validation = progressSchema.safeParse(body);

    if (!validation.success) {
      return errorResponse("Data progress tidak valid", 422);
    }

    const { lessonId, isCompleted } = validation.data;

    // Pastikan lesson ada
    const lesson = await prisma.lesson.findUnique({
      where: { id: lessonId },
    });

    if (!lesson) {
      return errorResponse("Materi tidak ditemukan.", 404);
    }

    const progress = await prisma.userProgress.upsert({
      where: {
        userId_lessonId: {
          userId: auth.user.userId,
          lessonId,
        },
      },
      create: {
        userId: auth.user.userId,
        lessonId,
        isCompleted,
        completedAt: isCompleted ? new Date() : null,
      },
      update: {
        isCompleted,
        completedAt: isCompleted ? new Date() : null,
      },
    });

    return successResponse(progress, "Progress belajar berhasil diperbarui!");
  } catch (error) {
    console.error("Update Progress Error:", error);
    return errorResponse("Gagal memperbarui progress belajar.", 500, error);
  }
}

export async function GET(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const totalLessons = await prisma.lesson.count();
    const completedProgress = await prisma.userProgress.findMany({
      where: {
        userId: auth.user.userId,
        isCompleted: true,
      },
      include: {
        lesson: {
          select: {
            id: true,
            title: true,
            characterCode: true,
            categoryId: true,
          },
        },
      },
    });

    const completedCount = completedProgress.length;
    const progressPercentage = totalLessons > 0 ? Math.round((completedCount / totalLessons) * 100) : 0;

    return successResponse({
      totalLessons,
      completedCount,
      progressPercentage,
      completedLessons: completedProgress,
    });
  } catch (error) {
    console.error("Get Progress Error:", error);
    return errorResponse("Gagal mengambil statistik progress belajar.", 500, error);
  }
}

