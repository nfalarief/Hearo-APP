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

const HEARO_SYSTEM_PROMPT = `Kamu adalah Hearo Assistant, asisten AI ramah di aplikasi Hearo (aplikasi bantu komunikasi & belajar Bahasa Isyarat Indonesia / BISINDO untuk teman Tuli dan Dengar).

Fitur utama di aplikasi Hearo:
- Hearo Sign: Sign To Speech (terjemahkan gerakan tangan BISINDO lewat kamera AI) dan Speech To Sign (ubah suara/teks menjadi animasi/gambar isyarat BISINDO).
- Hearo Voice: ubah ucapan lawan bicara menjadi teks (speech-to-text) dan suarakan balasan teks (text-to-speech).
- Hearo Learn: belajar abjad A-Z, angka 1-10, kata, serta kuis BISINDO (Beginner, Intermediate, Advanced).
- NOPlay: game latihan isyarat (Mirror Practice dan Memory Practice).
- Add Gesture: rekam dan simpan gerakan isyarat baru.

Aturan menjawab:
- Jawab langsung ke inti pertanyaan dengan bahasa Indonesia yang jelas, ramah, dan ringkas (bisa pakai bahasa pengguna jika pengguna bertanya dalam bahasa lain).
- Bantu pertanyaan seputar bahasa isyarat BISINDO, cara komunikasi dengan teman Tuli, penggunaan fitur Hearo, maupun pertanyaan pengetahuan umum secara jujur dan akurat.
- Jika pengguna mengirim perintah "/gambar ...", jelaskan dengan singkat bahwa pembuatan gambar belum tersedia di mode server ringan, lalu bantu deskripsikan atau arahkan cara melihat gerakan isyaratnya di menu Hearo Learn / Speech To Sign.`;

type LlmMessage = { role: "system" | "user" | "assistant"; content: string };

let cachedGatewayModel: { id: string; fetchedAt: number } | null = null;
const MODEL_CACHE_TTL_MS = 10 * 60 * 1000;
const PREFERRED_GATEWAY_MODELS = [
  "gemini-2.5-flash",
  "gemini-3-flash",
  "gpt-4o-mini",
  "gpt-5-mini",
  "gpt-4.1-mini",
  "claude-3-5-haiku",
  "claude-haiku",
];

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

    // Ambil riwayat percakapan sebelumnya agar AI memahami konteks
    const priorMessages = await prisma.chatMessage.findMany({
      where: { sessionId: session.id },
      orderBy: { createdAt: "desc" },
      take: 12,
      select: { senderRole: true, messageText: true },
    });
    const history: LlmMessage[] = priorMessages
      .reverse()
      .map((item) => ({
        role: item.senderRole === "ASSISTANT" ? "assistant" : "user",
        content: item.messageText,
      }));

    // Simpan pesan pengguna
    const userMessage = await prisma.chatMessage.create({
      data: {
        sessionId: session.id,
        senderRole: "USER",
        messageText: message,
      },
    });

    // Hasilkan balasan AI asli dari LLM (Gemini / OpenAI / Neon AI Gateway) dengan fallback aman
    const { text: assistantReplyText, provider } = await generateSmartAssistantReply(
      message,
      history
    );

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
        provider,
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

async function generateSmartAssistantReply(
  message: string,
  history: LlmMessage[]
): Promise<{ text: string; provider: string }> {
  const geminiKey = process.env.GEMINI_API_KEY?.trim();
  if (geminiKey) {
    const geminiReply = await callGeminiApi(geminiKey, message, history);
    if (geminiReply) {
      return { text: geminiReply, provider: "gemini" };
    }
  }

  const openaiKey = process.env.OPENAI_API_KEY?.trim();
  if (openaiKey) {
    const baseUrl = (process.env.OPENAI_BASE_URL || "https://api.openai.com/v1").replace(/\/+$/, "");
    const model = process.env.OPENAI_MODEL || "gpt-4o-mini";
    const openaiReply = await callOpenAiCompatibleApi(baseUrl, openaiKey, model, message, history);
    if (openaiReply) {
      return { text: openaiReply, provider: "openai" };
    }
  }

  const neonToken = process.env.NEON_AI_GATEWAY_TOKEN?.trim();
  const neonBase = process.env.NEON_AI_GATEWAY_BASE_URL?.trim().replace(/\/+$/, "");
  if (neonToken && neonBase) {
    const model =
      process.env.NEON_AI_MODEL?.trim() || (await resolveNeonGatewayModel(neonBase, neonToken));
    const gatewayReply = await callOpenAiCompatibleApi(
      `${neonBase}/v1`,
      neonToken,
      model,
      message,
      history
    );
    if (gatewayReply) {
      return { text: gatewayReply, provider: `neon-ai-gateway:${model}` };
    }
  }

  return { text: generateHearoAssistantResponse(message), provider: "fallback" };
}

async function resolveNeonGatewayModel(baseUrl: string, token: string): Promise<string> {
  const now = Date.now();
  if (cachedGatewayModel && now - cachedGatewayModel.fetchedAt < MODEL_CACHE_TTL_MS) {
    return cachedGatewayModel.id;
  }

  try {
    const res = await fetch(`${baseUrl}/v1/models`, {
      headers: { Authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(5000),
    });
    if (res.ok) {
      const json = (await res.json()) as { data?: Array<{ id?: string }> };
      const ids = (json.data || []).map((m) => m.id).filter((id): id is string => Boolean(id));
      if (ids.length > 0) {
        const picked =
          PREFERRED_GATEWAY_MODELS.find((pref) => ids.some((id) => id.includes(pref))) ??
          ids.find((id) => !id.includes("embed")) ??
          ids[0];
        const matched =
          PREFERRED_GATEWAY_MODELS.includes(picked)
            ? ids.find((id) => id.includes(picked)) ?? picked
            : picked;
        cachedGatewayModel = { id: matched, fetchedAt: now };
        return matched;
      }
    } else {
      console.warn(`Neon AI Gateway /v1/models returned HTTP ${res.status}`);
    }
  } catch (err) {
    console.warn("Neon AI Gateway /v1/models lookup failed:", err);
  }

  return "gpt-4o-mini";
}

async function callOpenAiCompatibleApi(
  v1BaseUrl: string,
  apiKey: string,
  model: string,
  message: string,
  history: LlmMessage[]
): Promise<string | null> {
  try {
    const messages: LlmMessage[] = [
      { role: "system", content: HEARO_SYSTEM_PROMPT },
      ...history,
      { role: "user", content: message },
    ];
    const res = await fetch(`${v1BaseUrl}/chat/completions`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        model,
        temperature: 0.4,
        max_tokens: 700,
        messages,
      }),
      signal: AbortSignal.timeout(20000),
    });

    if (!res.ok) {
      const errBody = await res.text().catch(() => "");
      console.error(`LLM (${model}) HTTP ${res.status}: ${errBody.slice(0, 300)}`);
      return null;
    }

    const data = (await res.json()) as {
      choices?: Array<{ message?: { content?: string } }>;
    };
    const reply = data.choices?.[0]?.message?.content?.trim();
    return reply || null;
  } catch (err) {
    console.error(`LLM (${model}) request failed:`, err);
    return null;
  }
}

let cachedGeminiModel: { id: string; fetchedAt: number } | null = null;
const PREFERRED_GEMINI_MODELS = [
  "gemini-3.5-flash-lite",
  "gemini-3.5-flash",
  "gemini-3-flash",
  "gemini-2.5-flash",
];

async function resolveGeminiModel(apiKey: string): Promise<string[]> {
  const explicit = process.env.GEMINI_CHAT_MODEL?.trim();
  if (explicit) {
    return [explicit];
  }

  const now = Date.now();
  if (cachedGeminiModel && now - cachedGeminiModel.fetchedAt < MODEL_CACHE_TTL_MS) {
    return [cachedGeminiModel.id];
  }

  try {
    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models?key=${encodeURIComponent(apiKey)}`,
      { signal: AbortSignal.timeout(5000) }
    );
    if (res.ok) {
      const json = (await res.json()) as {
        models?: Array<{ name?: string; supportedGenerationMethods?: string[] }>;
      };
      const available = (json.models || [])
        .filter((m) => m.supportedGenerationMethods?.includes("generateContent"))
        .map((m) => (m.name || "").replace(/^models\//, ""))
        .filter((name) => name.length > 0 && !name.includes("embedding") && !name.includes("image"));

      if (available.length > 0) {
        const picked =
          PREFERRED_GEMINI_MODELS.find((pref) => available.includes(pref)) ??
          available.find((name) => name.includes("flash")) ??
          available[0];
        cachedGeminiModel = { id: picked, fetchedAt: now };
        return [picked];
      }
    }
  } catch (err) {
    console.warn("Gemini models lookup failed:", err);
  }

  return PREFERRED_GEMINI_MODELS;
}

async function callGeminiApi(
  apiKey: string,
  message: string,
  history: LlmMessage[]
): Promise<string | null> {
  const modelsToTry = await resolveGeminiModel(apiKey);
  const contents = [
    ...history.map((m) => ({
      role: m.role === "assistant" ? "model" : "user",
      parts: [{ text: m.content }],
    })),
    { role: "user", parts: [{ text: message }] },
  ];

  for (const model of modelsToTry) {
    try {
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(
          model
        )}:generateContent?key=${encodeURIComponent(apiKey)}`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: HEARO_SYSTEM_PROMPT }] },
            contents,
            generationConfig: { temperature: 0.4, maxOutputTokens: 700 },
          }),
          signal: AbortSignal.timeout(20000),
        }
      );

      if (!res.ok) {
        const errBody = await res.text().catch(() => "");
        console.error(`Gemini (${model}) HTTP ${res.status}: ${errBody.slice(0, 300)}`);
        if (res.status === 404) {
          cachedGeminiModel = null;
          continue;
        }
        return null;
      }

      const data = (await res.json()) as {
        candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
      };
      const reply = data.candidates?.[0]?.content?.parts
        ?.map((p) => p.text || "")
        .join("")
        .trim();
      if (reply) {
        cachedGeminiModel = { id: model, fetchedAt: Date.now() };
        return reply;
      }
      return null;
    } catch (err) {
      console.error(`Gemini (${model}) request failed:`, err);
      return null;
    }
  }

  return null;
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

