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
    return "Halo! Saya Hearo Assistant. Ada yang bisa saya bantu? Anda bisa tanya tentang belajar huruf/angka isyarat, Hearo Sign, Hearo Voice, atau game latihan NOPlay.";
  }
  if (text.includes("angka")) {
    return "Anda bisa mempelajari angka 1–10 dalam bahasa isyarat di menu 'Hearo Learn' → 'Beginner' → 'Angka'.";
  }
  if (text.includes("belajar") || text.includes("huruf") || text.includes("abjad") || text.includes("alfabet")) {
    return "Anda bisa mulai mempelajari abjad A–Z dan angka 1–10 di menu 'Hearo Learn' pada level Beginner, lalu lanjut kuis Intermediate & kalimat S-P-O di Advanced!";
  }
  if (text.includes("suara") || text.includes("voice") || text.includes("bicara")) {
    return "Gunakan fitur 'Hearo Voice' untuk melihat percakapan sebagai teks atau mengetik balasan & memilih frasa cepat untuk disuarakan.";
  }
  if (text.includes("sign") || text.includes("kamera") || text.includes("deteksi") || text.includes("terjemah")) {
    return "Buka menu 'Hearo Sign' untuk menerjemahkan gerakan bahasa isyarat BISINDO melalui kamera secara langsung menggunakan model AI.";
  }
  if (text.includes("game") || text.includes("noplay") || text.includes("mirror") || text.includes("memory")) {
    return "Di menu 'NOPlay', Anda bisa berlatih meniru gerakan lewat 'Mirror Practice' atau menguji ingatan kosakata lewat 'Memory Practice'.";
  }
  if (text.includes("gestur") || text.includes("gesture") || text.includes("gerakan")) {
    return "Anda dapat melihat koleksi gerakan atau mengajukan gerakan baru di menu 'Add Gesture' pada navigasi bawah.";
  }
  if (text.includes("terima kasih") || text.includes("makasih") || text.includes("thanks")) {
    return "Sama-sama! Senang bisa membantu komunikasi Anda bersama Hearo AI.";
  }
  return "Terima kasih telah menghubungi Hearo Assistant! Saya siap membantu seputar Hearo Sign, Hearo Voice, Hearo Learn, NOPlay, maupun Add Gesture.";
}

