import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser } from "@/lib/auth-middleware";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const categoryId = searchParams.get("categoryId");
    const categoryName = searchParams.get("categoryName"); // 'Abjad' atau 'Angka'
    const levelCode = searchParams.get("levelCode"); // 'beginner', 'intermediate', 'advanced'
    const lessonType = searchParams.get("lessonType"); // 'STUDY', 'QUIZ_WORD', 'QUIZ_SPO'

    const user = getAuthUser(req);

    const whereClause: Record<string, unknown> = {};

    if (categoryId) {
      whereClause.categoryId = categoryId;
    } else if (categoryName) {
      whereClause.category = {
        name: { contains: categoryName },
      };
    } else if (levelCode) {
      whereClause.category = {
        level: { code: levelCode },
      };
    }

    if (lessonType) {
      whereClause.lessonType = lessonType;
    }

    const lessons = await prisma.lesson.findMany({
      where: whereClause,
      orderBy: { orderIndex: "asc" },
      include: {
        category: {
          select: {
            id: true,
            name: true,
            level: { select: { id: true, code: true, title: true } },
          },
        },
        ...(user
          ? {
              progress: {
                where: { userId: user.userId },
                select: {
                  isCompleted: true,
                  score: true,
                  isCorrect: true,
                  attempts: true,
                  lastAnswer: true,
                  completedAt: true,
                },
              },
            }
          : {}),
      },
    });

    const formattedLessons = lessons.map((lesson) => {
      const userProgress =
        user && Array.isArray((lesson as any).progress) && (lesson as any).progress.length > 0
          ? (lesson as any).progress[0]
          : null;

      const isCompleted = userProgress ? userProgress.isCompleted : false;

      return {
        id: lesson.id,
        lessonType: lesson.lessonType,
        title: lesson.title,
        characterCode: lesson.characterCode,
        imageUrl: lesson.imageUrl,
        animationUrl: lesson.animationUrl,
        howToSign: lesson.howToSign,
        handPosition: lesson.handPosition,
        tips: lesson.tips,
        usageExample: lesson.usageExample,

        // Kuis Fields (Intermediate & Advanced)
        questionText: lesson.questionText,
        options: lesson.options,
        scrambledWords: lesson.scrambledWords,
        explanation: isCompleted ? lesson.explanation : undefined, // Penjelasan terbuka jika sudah selesai
        spo:
          lesson.lessonType === "QUIZ_SPO" && isCompleted
            ? {
                subject: lesson.spoSubject,
                predicate: lesson.spoPredicate,
                object: lesson.spoObject,
              }
            : undefined,

        orderIndex: lesson.orderIndex,
        category: lesson.category,
        isCompleted,
        userProgress: userProgress
          ? {
              score: userProgress.score,
              isCorrect: userProgress.isCorrect,
              attempts: userProgress.attempts,
              completedAt: userProgress.completedAt,
            }
          : null,
      };
    });

    return successResponse(formattedLessons, "Materi & kuis pembelajaran berhasil diambil.");
  } catch (error) {
    console.error("Get Lessons Error:", error);
    return errorResponse("Gagal mengambil materi pembelajaran.", 500, error);
  }
}
