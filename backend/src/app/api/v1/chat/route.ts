import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireAuth } from "@/lib/auth-middleware";
import { z } from "zod";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const chatMessageSchema = z.object({
  sessionId: z.string().optional(),
  message: z.string().min(1, "Pesan tidak boleh kosong"),
});

// POST: Kirim pesan ke Asisten AI
export async function POST(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const body = await req.json();
    const validation = chatMessageSchema.safeParse(body);

    if (!validation.success) {
      return errorResponse("Format pesan tidak valid", 422);
    }

    const { message, sessionId } = validation.data;

    // Dapatkan atau buat sesi chat baru
    let session;
    if (sessionId) {
      session = await prisma.chatSession.findFirst({
        where: { id: sessionId, userId: auth.user.userId },
      });
    }

    if (!session) {
      session = await prisma.chatSession.create({
        data: {
          userId: auth.user.userId,
          title: message.slice(0, 30) + (message.length > 30 ? "..." : ""),
        },
      });
    }

    // Simpan pesan pengguna
    const userMessage = await prisma.chatMessage.create({
      data: {
        sessionId: session.id,
        senderRole: "USER",
        messageText: message,
      },
    });

    // Respons Asisten AI (Mock / Fallback Contextual Assistant)
    // Dapat dihubungkan langsung ke Google Gemini API dengan GEMINI_API_KEY
    const assistantReplyText = generateHearoAssistantResponse(message);

    const assistantMessage = await prisma.chatMessage.create({
      data: {
        sessionId: session.id,
        senderRole: "ASSISTANT",
        messageText: assistantReplyText,
      },
    });

    return successResponse(
      {
        sessionId: session.id,
        userMessage,
        assistantMessage,
      },
      "Pesan berhasil diproses."
    );
  } catch (error) {
    console.error("Chat Error:", error);
    return errorResponse("Gagal memproses pesan chat.", 500, error);
  }
}

// GET: Ambil sesi chat atau riwayat pesan
export async function GET(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const { searchParams } = new URL(req.url);
    const sessionId = searchParams.get("sessionId");

    if (sessionId) {
      const messages = await prisma.chatMessage.findMany({
        where: {
          sessionId,
          session: { userId: auth.user.userId },
        },
        orderBy: { createdAt: "asc" },
      });
      return successResponse(messages, "Riwayat pesan berhasil diambil.");
    }

    const sessions = await prisma.chatSession.findMany({
      where: { userId: auth.user.userId },
      orderBy: { updatedAt: "desc" },
      include: {
        _count: { select: { messages: true } },
      },
    });

    return successResponse(sessions, "Daftar percakapan berhasil diambil.");
  } catch (error) {
    console.error("Get Chat Sessions Error:", error);
    return errorResponse("Gagal mengambil percakapan.", 500, error);
  }
}

function generateHearoAssistantResponse(input: string): string {
  const text = input.toLowerCase();
  if (text.includes("halo") || text.includes("hai") || text.includes("hi")) {
    return "Halo! Saya Hearo Assistant. Ada yang bisa saya bantu terkait komunikasi atau pembelajaran bahasa isyarat hari ini?";
  }
  if (text.includes("belajar") || text.includes("isyarat") || text.includes("abjad") || text.includes("huruf")) {
    return "Anda bisa mulai mempelajari abjad dan angka di menu 'Hearo Learn' pada level Beginner. Setiap huruf dilengkapi panduan posisi tangan dan tips khusus!";
  }
  if (text.includes("suara") || text.includes("voice") || text.includes("bicara")) {
    return "Gunakan fitur 'Hearo Voice' untuk mengonversi suara teman dengar menjadi teks secara real-time, atau ketik balasan untuk disuarakan secara otomatis.";
  }
  return "Terima kasih telah berkomunikasi dengan Hearo AI. Fitur ini dirancang untuk mendukung komunikasi inklusif tanpa batas bagi teman Tuli dan Dengar!";
}

