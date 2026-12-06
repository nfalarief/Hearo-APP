import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireAuth } from "@/lib/auth-middleware";
import { z } from "zod";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const quizSubmitSchema = z.object({
  lessonId: z.string().min(1, "lessonId wajib diisi"),
  userAnswer: z.string().min(1, "Jawaban tidak boleh kosong"),
});

export async function POST(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const body = await req.json();
    const validation = quizSubmitSchema.safeParse(body);

    if (!validation.success) {
      const issues = validation.error.issues.map((i) => i.message).join(", ");
      return errorResponse(issues, 422);
    }

    const { lessonId, userAnswer } = validation.data;

    // Ambil materi kuis
    const lesson = await prisma.lesson.findUnique({
      where: { id: lessonId },
      include: {
        category: {
          include: { level: true },
        },
      },
    });

    if (!lesson) {
      return errorResponse("Materi pembelajaran / kuis tidak ditemukan.", 404);
    }

    // Normalisasi teks untuk perbandingan (abaikan spasi berlebih dan huruf besar/kecil)
    const normalizedUserAnswer = userAnswer.trim().toLowerCase().replace(/\s+/g, " ");
    const normalizedCorrectAnswer = (lesson.correctAnswer || "").trim().toLowerCase().replace(/\s+/g, " ");

    const isCorrect = normalizedUserAnswer === normalizedCorrectAnswer;
    const score = isCorrect ? 100 : 0;

    // Ambil data progres sebelumnya jika ada
    const existingProgress = await prisma.userProgress.findUnique({
      where: {
        userId_lessonId: {
          userId: auth.user.userId,
          lessonId,
        },
      },
    });

    const attempts = (existingProgress?.attempts || 0) + 1;
    const isCompleted = isCorrect ? true : existingProgress?.isCompleted ?? false;

    // Simpan progres pembelajaran pengguna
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
        score,
        lastAnswer: userAnswer.trim(),
        isCorrect,
        attempts: 1,
        completedAt: isCorrect ? new Date() : null,
      },
      update: {
        isCompleted,
        score: isCorrect ? 100 : existingProgress?.score || 0,
        lastAnswer: userAnswer.trim(),
        isCorrect,
        attempts,
        completedAt: isCorrect ? new Date() : existingProgress?.completedAt,
      },
    });

    return successResponse(
      {
        lessonId: lesson.id,
        lessonTitle: lesson.title,
        lessonType: lesson.lessonType,
        isCorrect,
        score,
        userAnswer: userAnswer.trim(),
        correctAnswer: lesson.correctAnswer,
        explanation: lesson.explanation || "Jawaban Anda telah diperiksa oleh sistem Hearo AI.",
        spo:
          lesson.lessonType === "QUIZ_SPO"
            ? {
                subject: lesson.spoSubject,
                predicate: lesson.spoPredicate,
                object: lesson.spoObject,
              }
            : null,
        progress: {
          isCompleted: progress.isCompleted,
          attempts: progress.attempts,
          completedAt: progress.completedAt,
        },
      },
      isCorrect ? "Selamat! Jawaban Anda benar." : "Jawaban belum tepat, silakan coba lagi!"
    );
  } catch (error) {
    console.error("Submit Quiz Error:", error);
    return errorResponse("Gagal memeriksa jawaban kuis.", 500, error);
  }
}
