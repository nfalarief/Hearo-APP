import React, { useState } from 'react';
import { Icon } from '@iconify/react';
import { apiRequest } from '../services/api';

const SPOK_TAG_COLORS = {
  S: 'bg-[#007EDA]',
  P: 'bg-[#16A34A]',
  O: 'bg-[#EA580C]',
  K: 'bg-[#9333EA]',
};

export default function HearoRefineView() {
  const [sentence, setSentence] = useState('');
  const [result, setResult] = useState(null);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [errorMessage, setErrorMessage] = useState('');

  const handleSubmit = async (event) => {
    event.preventDefault();
    const kalimat = sentence.trim();
    if (!kalimat) {
      setErrorMessage('Masukkan kalimat sebelum menjalankan Hearo Refine.');
      return;
    }

    setErrorMessage('');
    setResult(null);
    setIsSubmitting(true);
    try {
      const response = await apiRequest('/spok/refine', {
        method: 'POST',
        body: { kalimat },
      });
      setResult(response.data);
    } catch (error) {
      setErrorMessage(`Analisis kalimat gagal: ${error.message}`);
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="space-y-6">
      <section className="overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-xs">
        <div className="flex flex-col gap-3 bg-gradient-to-r from-[#EAF5FF] to-white p-6 md:flex-row md:items-center md:justify-between md:p-8">
          <div>
            <span className="inline-flex items-center gap-1.5 rounded-full bg-[#EEF4FF] px-3 py-1 text-[11px] font-bold text-[#007EDA]">
              <Icon icon="lucide:sparkles" className="h-3.5 w-3.5" />
              Analisis struktur SPOK
            </span>
            <h2 className="mt-3 text-xl font-extrabold text-[#102A43] md:text-2xl">
              Hearo Refine Studio
            </h2>
            <p className="mt-1 max-w-2xl text-sm leading-relaxed text-slate-500">
              Susun kata sesuai pola SPOK tanpa mengubah kata yang dimasukkan.
            </p>
          </div>
          <div className="hidden h-16 w-16 shrink-0 items-center justify-center rounded-2xl bg-[#007EDA] text-white shadow-sm sm:flex">
            <Icon icon="lucide:wand-sparkles" className="h-8 w-8" />
          </div>
        </div>
      </section>

      <div className="grid items-start gap-5 lg:grid-cols-2">
        <form
          onSubmit={handleSubmit}
          className="space-y-4 rounded-2xl border border-slate-200/80 bg-white p-5 shadow-xs md:p-6"
        >
          <div>
            <label htmlFor="hearo-refine-sentence" className="text-sm font-bold text-[#102A43]">
              Kalimat isyarat
            </label>
            <p className="mt-1 text-xs text-slate-500">
              Ketik susunan kata yang ingin dianalisis. Maksimal 255 karakter.
            </p>
          </div>
          <div className="relative">
            <textarea
              id="hearo-refine-sentence"
              rows={5}
              maxLength={255}
              required
              value={sentence}
              onChange={(event) => setSentence(event.target.value)}
              placeholder="Contoh: ibu pasar pergi"
              className="w-full resize-y rounded-xl border border-slate-200 bg-[#F8FAFC] p-4 pr-11 text-sm font-medium text-[#102A43] outline-none transition placeholder:text-slate-400 focus:border-[#007EDA] focus:bg-white focus:ring-2 focus:ring-[#007EDA]/20"
            />
            {sentence && (
              <button
                type="button"
                onClick={() => {
                  setSentence('');
                  setResult(null);
                  setErrorMessage('');
                }}
                aria-label="Hapus kalimat"
                className="absolute right-3 top-3 rounded-full p-1 text-slate-400 hover:bg-slate-100 hover:text-slate-700"
              >
                <Icon icon="lucide:x" className="h-4 w-4" />
              </button>
            )}
          </div>
          {errorMessage && (
            <p role="alert" className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-xs font-medium text-rose-700">
              {errorMessage}
            </p>
          )}
          <button
            type="submit"
            disabled={isSubmitting || !sentence.trim()}
            className="inline-flex w-full items-center justify-center gap-2 rounded-xl bg-[#007EDA] px-5 py-3.5 text-sm font-bold text-white transition hover:bg-[#0066B2] disabled:cursor-not-allowed disabled:opacity-60"
          >
            <Icon icon="lucide:sparkles" className="h-4 w-4" />
            {isSubmitting ? 'Menganalisis...' : 'Analisis kalimat'}
          </button>
        </form>

        <section
          aria-live="polite"
          className={`min-h-[260px] rounded-2xl border p-5 shadow-xs md:p-6 ${
            result ? 'border-amber-200 bg-[#FEF9C3]' : 'border-slate-200/80 bg-white'
          }`}
        >
          {result ? (
            <div className="space-y-4">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className={`inline-flex items-center gap-1.5 rounded-full border bg-white px-3 py-1 text-xs font-bold ${
                  result.statusBaku
                    ? 'border-emerald-300 text-emerald-700'
                    : 'border-sky-300 text-sky-700'
                }`}>
                  <Icon icon={result.statusBaku ? 'lucide:check' : 'lucide:arrow-right'} className="h-3.5 w-3.5" />
                  {result.statusBaku ? 'Susunan sudah SPOK' : 'Susunan disesuaikan'}
                </span>
                <span className="text-xs font-semibold text-amber-900">{result.message}</span>
              </div>

              <div className="rounded-xl border border-amber-200 bg-white/70 p-4">
                <p className="text-[10px] font-bold uppercase tracking-wider text-slate-500">
                  Kalimat awal
                </p>
                <p className="mt-1 text-xs text-slate-500 line-through">{result.original}</p>
                <p className="mt-3 text-lg font-extrabold leading-snug text-[#102A43] md:text-xl">
                  {result.corrected}
                </p>
              </div>

              <div className="flex flex-wrap gap-2">
                {(result.tags || []).map((tag, index) => (
                  <span
                    key={`${tag.role}-${index}`}
                    className={`${SPOK_TAG_COLORS[tag.role] || 'bg-slate-500'} rounded-md px-2.5 py-1 text-[11px] font-bold text-white`}
                  >
                    {tag.label}
                  </span>
                ))}
              </div>

              {result.missing?.length > 0 && (
                <p className="text-xs font-semibold text-amber-900">
                  Unsur yang belum ada: {result.missing.join(', ')}
                </p>
              )}
            </div>
          ) : (
            <div className="flex min-h-[212px] flex-col items-center justify-center text-center">
              <span className="flex h-12 w-12 items-center justify-center rounded-2xl bg-[#EEF4FF] text-[#007EDA]">
                <Icon icon="lucide:languages" className="h-6 w-6" />
              </span>
              <h3 className="mt-4 text-sm font-extrabold text-[#102A43]">Hasil analisis akan muncul di sini</h3>
              <p className="mt-1 max-w-sm text-xs leading-relaxed text-slate-500">
                Tinjau kalimat yang sudah dirapikan beserta penanda Subjek, Predikat, Objek, dan Keterangan.
              </p>
            </div>
          )}
        </section>
      </div>
    </div>
  );
}
