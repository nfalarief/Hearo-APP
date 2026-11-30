import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireAuth } from "@/lib/auth-middleware";
import { z } from "zod";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const addGestureSchema = z.object({
  gestureName: z.string().min(2, "Nama gestur minimal 2 karakter"),
  description: z.string().optional(),
  mediaUrl: z.string().min(1, "URL media/video gestur wajib diisi"),
});

// POST: Kontribusi gestur baru dari user
export async function POST(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const body = await req.json();
    const validation = addGestureSchema.safeParse(body);

    if (!validation.success) {
      return errorResponse("Data gestur tidak valid", 422);
    }

    const { gestureName, description, mediaUrl } = validation.data;

    const gesture = await prisma.customGesture.create({
      data: {
        userId: auth.user.userId,
        gestureName,
        description,
        mediaUrl,
        status: "PENDING",
      },
    });

    return successResponse(
      gesture,
      "Pengajuan gestur berhasil dikirim! Menunggu tinjauan tim Hearo AI.",
      201
    );
  } catch (error) {
    console.error("Submit Gesture Error:", error);
    return errorResponse("Gagal mengirim pengajuan gestur.", 500, error);
  }
}

// GET: Ambil daftar gestur yang diajukan oleh user yang sedang login
export async function GET(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const gestures = await prisma.customGesture.findMany({
      where: { userId: auth.user.userId },
      orderBy: { createdAt: "desc" },
    });

    return successResponse(gestures, "Daftar pengajuan gestur Anda berhasil diambil.");
  } catch (error) {
    console.error("Get Gestures Error:", error);
    return errorResponse("Gagal mengambil data pengajuan gestur.", 500, error);
  }
}

