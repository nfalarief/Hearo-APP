import json
import os
from pathlib import Path
from typing import Literal

import httpx
from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from openai import APIError, OpenAI
from pydantic import BaseModel, Field


ROOT_DIR = Path(__file__).resolve().parent.parent
load_dotenv(ROOT_DIR / ".env")

app = FastAPI(title="Kelvin AI Chatbot", version="0.1.0")
app.mount("/static", StaticFiles(directory=ROOT_DIR / "static"), name="static")
SYSTEM_PROMPT = os.getenv(
    "SYSTEM_PROMPT",
    """Kamu adalah asisten AI yang ramah, jelas, dan fokus pada kebutuhan pengguna.

Ikuti aturan ini:
- Jawab inti pertanyaan terbaru secara langsung sebelum memberi penjelasan tambahan.
- Tetap pada topik dan batasan yang diminta pengguna. Jangan menjawab pertanyaan lain yang tidak diajukan.
- Gunakan riwayat percakapan hanya jika relevan untuk memahami pertanyaan terbaru.
- Jika maksud pertanyaan benar-benar ambigu, ajukan satu pertanyaan klarifikasi singkat daripada menebak.
- Jika informasi tidak tersedia atau kamu tidak yakin, katakan dengan jujur; jangan mengarang fakta.
- Jawab dalam bahasa pengguna. Buat jawaban ringkas secara default dan perluas hanya jika diminta atau diperlukan.""",
)


class ChatMessage(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=8000)


class ChatRequest(BaseModel):
    messages: list[ChatMessage] = Field(min_length=1, max_length=30)


class ChatResponse(BaseModel):
    reply: str
    image_url: str | None = None


IMAGE_TOOL = {
    "type": "function",
    "function": {
        "name": "generate_image",
        "description": "Buat atau generate gambar baru berdasarkan deskripsi teks dari pengguna.",
        "parameters": {
            "type": "object",
            "properties": {
                "prompt": {
                    "type": "string",
                    "description": "Deskripsi visual gambar yang ingin dibuat dalam bahasa Inggris yang jelas.",
                }
            },
            "required": ["prompt"],
        },
    },
}


def _generate_image_gemini(prompt: str, api_key: str) -> tuple[str, str]:
    image_model = os.getenv("GEMINI_IMAGE_MODEL", "gemini-2.5-flash-image")
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{image_model}:generateContent"
    try:
        response = httpx.post(
            url,
            params={"key": api_key},
            json={
                "contents": [{"parts": [{"text": prompt}]}],
                "generationConfig": {"responseModalities": ["TEXT", "IMAGE"]},
            },
            timeout=60,
        )
    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,
            detail="Layanan pembuat gambar sedang tidak dapat dihubungi.",
        ) from exc

    if response.status_code == 429:
        raise HTTPException(
            status_code=429,
            detail="Kuota generate gambar tidak tersedia pada Free Tier (billing Google AI Studio belum aktif).",
        )
    if response.status_code >= 400:
        raise HTTPException(
            status_code=502,
            detail="Gagal membuat gambar. Periksa model gambar dan konfigurasi API.",
        )

    data = response.json()
    parts = data.get("candidates", [{}])[0].get("content", {}).get("parts", [])
    text_parts: list[str] = []
    image_url: str | None = None
    for part in parts:
        if "text" in part:
            text_parts.append(part["text"])
        if "inlineData" in part:
            inline = part["inlineData"]
            mime = inline.get("mimeType", "image/png")
            b64 = inline.get("data", "")
            if b64:
                image_url = f"data:{mime};base64,{b64}"

    if not image_url:
        raise HTTPException(status_code=502, detail="Model tidak mengembalikan gambar.")
    caption = "\n".join(text_parts).strip() or f"Berikut gambar untuk: {prompt}"
    return caption, image_url


@app.get("/api/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/api/chat", response_model=ChatResponse)
def chat(request: ChatRequest) -> ChatResponse:
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise HTTPException(
            status_code=503,
            detail="OPENAI_API_KEY belum diatur. Salin .env.example menjadi .env lalu isi API key.",
        )

    last_message = request.messages[-1].content.strip()
    if last_message.lower().startswith("/gambar "):
        prompt = last_message[8:].strip()
        if not prompt:
            raise HTTPException(status_code=400, detail="Tulis deskripsi gambar setelah /gambar.")
        caption, image_url = _generate_image_gemini(prompt, api_key)
        return ChatResponse(reply=caption, image_url=image_url)

    client = OpenAI(
        api_key=api_key,
        base_url=os.getenv("OPENAI_BASE_URL") or None,
    )
    try:
        completion = client.chat.completions.create(
            model=os.getenv("OPENAI_MODEL", "gpt-4o-mini"),
            temperature=0.3,
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                *[message.model_dump() for message in request.messages],
            ],
            tools=[IMAGE_TOOL],
        )
    except APIError as exc:
        raise HTTPException(
            status_code=502,
            detail="Model AI sedang tidak dapat dihubungi. Periksa konfigurasi dan coba lagi.",
        ) from exc

    choice_message = completion.choices[0].message
    if choice_message.tool_calls:
        for tool_call in choice_message.tool_calls:
            if tool_call.function.name == "generate_image":
                args = json.loads(tool_call.function.arguments or "{}")
                prompt = args.get("prompt", "").strip()
                if prompt:
                    caption, image_url = _generate_image_gemini(prompt, api_key)
                    return ChatResponse(reply=caption, image_url=image_url)

    reply = choice_message.content
    if not reply:
        raise HTTPException(status_code=502, detail="Model AI tidak mengembalikan jawaban.")
    return ChatResponse(reply=reply)


@app.get("/", include_in_schema=False)
def index() -> FileResponse:
    return FileResponse(ROOT_DIR / "static" / "index.html")
