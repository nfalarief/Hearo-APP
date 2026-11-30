import { prisma } from "@/lib/prisma";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

export async function GET() {
  try {
    const levels = await prisma.learningLevel.findMany({
      orderBy: { orderIndex: "asc" },
      include: {
        categories: {
          orderBy: { orderIndex: "asc" },
          include: {
            _count: {
              select: { lessons: true },
            },
          },
        },
      },
    });

    return successResponse(levels, "Daftar level pembelajaran berhasil diambil.");
  } catch (error) {
    console.error("Get Levels Error:", error);
    return errorResponse("Gagal mengambil level pembelajaran.", 500, error);
  }
}

