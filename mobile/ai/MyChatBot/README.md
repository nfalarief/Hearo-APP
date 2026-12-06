# Kelvin AI Chatbot

Prototipe chatbot web sederhana menggunakan Python, FastAPI, dan OpenAI API. Model sudah dilatih sebelumnya, jadi proyek ini tidak melatih LLM sendiri.

## Persiapan

1. Pasang Python 3.10 atau lebih baru.
2. Buat dan aktifkan virtual environment:

   ```powershell
   py -m venv .venv
   .\.venv\Scripts\Activate.ps1
   ```

3. Pasang dependensi:

   ```powershell
   pip install -r requirements.txt
   ```

4. Salin `.env.example` menjadi `.env`, lalu isi `OPENAI_API_KEY` dengan API key yang valid. Jangan bagikan atau commit file `.env`.
   Jika file `.env` sudah ada, perbarui `SYSTEM_PROMPT` di dalamnya agar instruksi baru digunakan.
5. Jalankan aplikasi:

   ```powershell
   uvicorn app.main:app --reload
   ```

6. Buka <http://127.0.0.1:8000> di browser.

Dokumentasi endpoint tersedia di <http://127.0.0.1:8000/docs>. Riwayat chat saat ini disimpan di memori halaman browser dan akan hilang ketika halaman ditutup atau dimuat ulang.
