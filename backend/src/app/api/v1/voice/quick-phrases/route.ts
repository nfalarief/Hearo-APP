import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { getAuthUser, requireAuth } from "@/lib/auth-middleware";
import { z } from "zod";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

// GET: Ambil quick phrases default + kustom user jika login
export async function GET(req: NextRequest) {
  try {
    const user = getAuthUser(req);

    const phrases = await prisma.quickPhrase.findMany({
      where: {
        OR: [{ userId: null }, ...(user ? [{ userId: user.userId }] : [])],
      },
      orderBy: { orderIndex: "asc" },
    });

    return successResponse(phrases, "Daftar frasa cepat berhasil diambil.");
  } catch (error) {
    console.error("Get Quick Phrases Error:", error);
    return errorResponse("Gagal mengambil frasa cepat.", 500, error);
  }
}

const addPhraseSchema = z.object({
  phraseText: z.string().min(1, "Teks frasa tidak boleh kosong").max(200, "Maksimal 200 karakter"),
});

// POST: Tambah frasa kustom
export async function POST(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const body = await req.json();
    const validation = addPhraseSchema.safeParse(body);

    if (!validation.success) {
      return errorResponse("Teks frasa tidak valid", 422);
    }

    const { phraseText } = validation.data;

    const count = await prisma.quickPhrase.count({
      where: { userId: auth.user.userId },
    });

    const newPhrase = await prisma.quickPhrase.create({
      data: {
        userId: auth.user.userId,
        phraseText,
        orderIndex: count + 1,
      },
    });

    return successResponse(newPhrase, "Frasa cepat kustom berhasil ditambahkan!", 201);
  } catch (error) {
    console.error("Add Quick Phrase Error:", error);
    return errorResponse("Gagal menambahkan frasa cepat.", 500, error);
  }
}

