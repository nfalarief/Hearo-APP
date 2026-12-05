import React, { useEffect, useState } from 'react';
import { Icon } from '@iconify/react';
import { apiRequest } from '../services/api';

const sibiAssets = import.meta.glob('../assets/sibi/*.png', {
  eager: true,
  import: 'default',
});

const SIBI_LETTERS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
const SIBI_NUMBERS = '0123456789'.split('');
const SIBI_DESCRIPTIONS = {
  A: 'Kepalkan tangan dengan ibu jari menempel tegak di sisi samping jari telunjuk.',
  B: 'Rapatkan keempat jari lurus ke atas dan lipat ibu jari melintang di depan telapak tangan.',
  C: 'Lengkungkan seluruh jari dan ibu jari membentuk huruf C menghadap ke samping.',
  D: 'Acungkan jari telunjuk lurus ke atas, sementara ujung jari lainnya menyentuh ibu jari membentuk lingkaran.',
  E: 'Tekuk semua ujung jari ke arah telapak tangan dengan ibu jari terlipat di bawah jari-jari.',
  F: 'Temukan ujung jari telunjuk dan ibu jari membentuk lingkaran, sementara tiga jari lainnya lurus ke atas.',
  G: 'Arahkan jari telunjuk dan ibu jari sejajar mendatar ke samping dengan jari lainnya mengepal.',
  H: 'Arahkan jari telunjuk dan jari tengah sejajar mendatar ke samping, jari lainnya mengepal.',
  I: 'Acungkan jari kelingking lurus ke atas, sementara jari lainnya mengepal rapat.',
  J: 'Acungkan jari kelingking seperti huruf I lalu gerakkan melengkung membentuk huruf J di udara.',
  K: 'Acungkan jari telunjuk dan jari tengah membentuk huruf V dengan ibu jari berada di pangkal keduanya.',
  L: 'Acungkan jari telunjuk ke atas dan ibu jari ke samping membentuk sudut siku-siku (huruf L).',
  M: 'Selipkan ibu jari di bawah tiga jari (telunjuk, tengah, manis) yang terlipat ke depan.',
  N: 'Selipkan ibu jari di bawah dua jari (telunjuk dan tengah) yang terlipat ke depan.',
  O: 'Temukan semua ujung jari dengan ujung ibu jari membentuk lingkaran penuh seperti huruf O.',
  P: 'Bentuk posisi seperti huruf K namun arahkan jari telunjuk dan jari tengah menunjuk ke bawah.',
  Q: 'Bentuk posisi seperti huruf G namun arahkan jari telunjuk dan ibu jari menunjuk ke bawah.',
  R: 'Silangkan jari tengah di belakang jari telunjuk dengan kedua jari mengarah lurus ke atas.',
  S: 'Kepalkan tangan erat dengan ibu jari melintang di bagian depan jari-jari yang mengepal.',
  T: 'Selipkan ibu jari di antara jari telunjuk dan jari tengah pada tangan yang mengepal.',
  U: 'Acungkan jari telunjuk dan jari tengah rapat lurus ke atas, sementara jari lainnya mengepal.',
  V: 'Acungkan jari telunjuk dan jari tengah lurus ke atas membentuk huruf V.',
  W: 'Acungkan jari telunjuk, tengah, dan manis lurus ke atas membentuk tiga cabang huruf W.',
  X: 'Acungkan jari telunjuk lalu tekuk ruas tengahnya menyerupai kait.',
  Y: 'Rentangkan ibu jari dan jari kelingking ke luar, sementara tiga jari tengah terlipat ke telapak.',
  Z: 'Acungkan jari telunjuk lalu gerakkan membentuk pola garis zig-zag huruf Z di udara.',
  0: 'Temukan ujung seluruh jari dengan ibu jari membentuk bulatan angka nol.',
  1: 'Acungkan jari telunjuk lurus ke atas dengan telapak menghadap ke depan.',
  2: 'Acungkan jari telunjuk dan jari tengah membentuk huruf V menghadap ke depan.',
  3: 'Acungkan ibu jari, jari telunjuk, dan jari tengah secara bersamaan.',
  4: 'Acungkan keempat jari lurus ke atas dengan ibu jari terlipat ke telapak tangan.',
  5: 'Rentangkan kelima jari terbuka menghadap ke depan.',
  6: 'Temukan ujung jari kelingking dengan ibu jari, sementara tiga jari lainnya lurus ke atas.',
  7: 'Temukan ujung jari manis dengan ibu jari, sementara tiga jari lainnya lurus ke atas.',
  8: 'Temukan ujung jari tengah dengan ibu jari, sementara tiga jari lainnya lurus ke atas.',
  9: 'Temukan ujung jari telunjuk dengan ibu jari, sementara tiga jari lainnya lurus ke atas.',
};

const getSibiImageSrc = (character) => {
  const lower = String(character).toLowerCase();
  return sibiAssets[`../assets/sibi/${lower}.png`] || `/sibi/${lower}.png`;
};

export default function SibiDictionaryView() {
  const [selectedChar, setSelectedChar] = useState(null);
  const [dictionaryEntries, setDictionaryEntries] = useState([]);
  const [apiError, setApiError] = useState('');

  useEffect(() => {
    let active = true;
    apiRequest('/kamus')
      .then((response) => {
        if (active) setDictionaryEntries(response.data || []);
      })
      .catch((error) => {
        if (active) setApiError(`Gagal memuat data kamus: ${error.message}`);
      });

    return () => {
      active = false;
    };
  }, []);

  const selectedEntry = dictionaryEntries.find(
    (entry) => entry.karakter?.toUpperCase() === selectedChar?.toUpperCase()
      && entry.jenis_bahasa === 'SIBI'
  );

  return (
    <div className="space-y-6 pb-6">
      {apiError && (
        <p role="alert" className="rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-900">
          {apiError}
        </p>
      )}

      <section className="flex flex-col gap-4 rounded-2xl border border-slate-200/80 bg-white p-5 shadow-xs sm:flex-row sm:items-center sm:justify-between md:p-6">
        <div>
          <span className="inline-flex items-center gap-1.5 rounded-full bg-[#EEF4FF] px-3 py-1 text-[11px] font-extrabold text-[#007EDA]">
            <Icon icon="lucide:hand" className="h-3.5 w-3.5" />
            Sistem Isyarat Bahasa Indonesia
          </span>
          <h2 className="mt-3 text-2xl font-extrabold tracking-tight text-[#102A43] md:text-[28px]">
            Kamus SIBI
          </h2>
          <p className="mt-1 max-w-xl text-xs leading-relaxed text-slate-500 md:text-sm">
            Pilih huruf atau angka untuk melihat ilustrasi dan petunjuk gerakannya.
          </p>
        </div>
        <div className="flex items-center gap-2 rounded-xl border border-slate-200/60 bg-[#EEF4FF] px-4 py-3 text-xs text-slate-600">
          <Icon icon="lucide:lightbulb" className="h-4 w-4 shrink-0 text-[#007EDA]" />
          <span>SIBI cocok untuk ejaan formal dan ujian sekolah.</span>
        </div>
      </section>

      <section className="space-y-5 rounded-2xl border border-slate-200/80 bg-white p-5 shadow-xs md:p-8">
        <div className="flex items-center gap-2 text-sm font-extrabold text-[#102A43]">
          <Icon icon="lucide:layout-grid" className="h-4 w-4 text-[#007EDA]" />
          <h3>Pilih karakter untuk dipelajari</h3>
        </div>
        <div className="flex flex-col items-stretch gap-6 lg:flex-row lg:gap-8">
          <div className="grid flex-1 grid-cols-4 gap-3 sm:grid-cols-7">
            {SIBI_LETTERS.map((letter) => (
              <button
                key={letter}
                type="button"
                onClick={() => setSelectedChar(letter)}
                aria-label={`Pelajari huruf ${letter}`}
                className={`aspect-square rounded-xl text-sm font-extrabold transition md:text-base ${
                  selectedChar === letter
                    ? 'scale-[1.03] bg-[#007EDA] text-white shadow-md'
                    : 'bg-[#EEF4FF] text-[#102A43] hover:bg-[#007EDA] hover:text-white hover:shadow-sm'
                }`}
              >
                {letter}
              </button>
            ))}
          </div>
          <div className="h-[2px] w-full rounded-full bg-[#7CC4FA] lg:my-1 lg:h-auto lg:w-[3px]" />
          <div className="grid shrink-0 grid-cols-4 content-start gap-3 sm:grid-cols-5 lg:w-[290px] xl:w-[320px]">
            {SIBI_NUMBERS.map((number) => (
              <button
                key={number}
                type="button"
                onClick={() => setSelectedChar(number)}
                aria-label={`Pelajari angka ${number}`}
                className={`aspect-square rounded-xl text-sm font-extrabold transition md:text-base ${
                  selectedChar === number
                    ? 'scale-[1.03] bg-[#007EDA] text-white shadow-md'
                    : 'bg-[#EEF4FF] text-[#102A43] hover:bg-[#007EDA] hover:text-white hover:shadow-sm'
                }`}
              >
                {number}
              </button>
            ))}
          </div>
        </div>
      </section>

      {selectedChar && (
        <div
          role="presentation"
          onClick={() => setSelectedChar(null)}
          className="fixed inset-0 z-50 flex items-center justify-center bg-[#102A43]/60 p-4 backdrop-blur-xs"
        >
          <section
            role="dialog"
            aria-modal="true"
            aria-labelledby="sibi-dialog-title"
            onClick={(event) => event.stopPropagation()}
            className="w-full max-w-md space-y-4 rounded-3xl border border-slate-100 bg-white p-6 shadow-2xl"
          >
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2.5">
                <span className="h-3 w-3 rounded-full bg-[#FCD34D]" />
                <h3 id="sibi-dialog-title" className="text-base font-extrabold text-[#102A43] md:text-lg">
                  {isNaN(Number(selectedChar)) ? `Huruf ${selectedChar}` : `Angka ${selectedChar}`} – SIBI
                </h3>
              </div>
              <button
                type="button"
                onClick={() => setSelectedChar(null)}
                aria-label="Tutup detail isyarat"
                className="flex h-9 w-9 items-center justify-center rounded-full border border-slate-200/80 text-slate-600 transition hover:bg-slate-100"
              >
                <Icon icon="lucide:x" className="h-4 w-4" />
              </button>
            </div>

            <div className="relative flex min-h-[240px] items-center justify-center rounded-2xl bg-[#EEF4FF] p-6">
              <img
                src={selectedEntry?.media_url || getSibiImageSrc(selectedChar)}
                alt={`Isyarat SIBI ${selectedChar}`}
                className="max-h-48 w-auto object-contain"
              />
              <span className="absolute bottom-4 left-4 rounded-lg bg-[#475569] px-3.5 py-1.5 text-[11px] font-bold text-white">
                Tampak Depan
              </span>
            </div>

            <div className="space-y-1.5 rounded-2xl bg-[#EEF4FF] p-5">
              <div className="text-[11px] font-extrabold uppercase tracking-wider text-[#007EDA]">
                Petunjuk gerakan visual
              </div>
              <p className="text-xs leading-relaxed text-[#102A43] md:text-sm">
                {selectedEntry?.deskripsi || SIBI_DESCRIPTIONS[selectedChar]
                  || 'Peragakan posisi jari sesuai standar Sistem Isyarat Bahasa Indonesia (SIBI).'}
              </p>
            </div>
          </section>
        </div>
      )}
    </div>
  );
}
