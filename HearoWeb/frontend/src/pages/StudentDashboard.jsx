import React, { useEffect, useState } from 'react';
import { Icon } from '@iconify/react';
import HearoLogo from '../components/HearoLogo';
import StudentMateriView from '../components/StudentMateriView';
import StudentQuizView from '../components/StudentQuizView';
import StudentRiwayatView from '../components/StudentRiwayatView';
import StudentProfilView from '../components/StudentProfilView';
import SibiDictionaryView from '../components/SibiDictionaryView';
import { apiRequest } from '../services/api';
import {
  adaptLearningHistory,
  adaptMaterial,
  adaptQuiz,
} from '../services/adapters';

const SPOK_TAG_COLORS = {
  S: 'bg-[#007EDA]',
  P: 'bg-[#16A34A]',
  O: 'bg-[#EA580C]',
  K: 'bg-[#9333EA]',
};

export default function StudentDashboard({ user, onLogout }) {
  const [activeMenu, setActiveMenu] = useState('beranda');
  const [isSidebarCollapsed, setIsSidebarCollapsed] = useState(false);
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const isSidebarExpanded = !isSidebarCollapsed || isMobileMenuOpen;
  const [materials, setMaterials] = useState([]);
  const [quizzes, setQuizzes] = useState([]);
  const [learningHistory, setLearningHistory] = useState([]);
  const [connectedParents, setConnectedParents] = useState([]);
  const [classes, setClasses] = useState([]);
  const [selectedClassId, setSelectedClassId] = useState('');
  const [classTab, setClassTab] = useState('stream');
  const [classCode, setClassCode] = useState('');
  const [isJoiningClass, setIsJoiningClass] = useState(false);
  const [apiError, setApiError] = useState('');

  useEffect(() => {
    let active = true;
    Promise.all([
      apiRequest('/kelas'),
      apiRequest('/materi'),
      apiRequest('/kuis'),
      apiRequest('/riwayat-belajar'),
      apiRequest('/siswa/orang-tua'),
    ])
      .then(([classesResponse, materiResponse, quizResponse, historyResponse, parentResponse]) => {
        if (!active) return;
        setClasses(classesResponse.data || []);
        setMaterials((materiResponse.data || []).map(adaptMaterial));
        const history = (historyResponse.data || []).map(adaptLearningHistory);
        const latestScoreByQuiz = new Map();
        history.forEach((attempt) => {
          if (!latestScoreByQuiz.has(attempt.quizId)) {
            latestScoreByQuiz.set(attempt.quizId, attempt);
          }
        });
        setQuizzes(
          (quizResponse.data || [])
            .map(adaptQuiz)
            .filter((quiz) => quiz.questions.length > 0)
            .map((quiz) => {
              const latestAttempt = latestScoreByQuiz.get(quiz.id);
              return latestAttempt
                ? {
                    ...quiz,
                    lastScore: latestAttempt.score,
                    status: latestAttempt.passed ? 'passed' : 'attempted',
                  }
                : quiz;
            })
        );
        setLearningHistory(history);
        setConnectedParents((parentResponse.data || []).map((parent) => ({
          id: parent.id_orang_tua,
          name: parent.nama,
          email: parent.email,
          phone: parent.no_telepon || '',
        })));
      })
      .catch((error) => {
        if (active) setApiError(`Gagal memuat data belajar: ${error.message}`);
      });

    return () => {
      active = false;
    };
  }, []);

  // State interaktif untuk Hearo Refine Studio (Koreksi SPOK)
  const [signInput, setSignInput] = useState('');
  const [refinedResult, setRefinedResult] = useState(null);
  const [isRefining, setIsRefining] = useState(false);

  const [studentName, setStudentName] = useState(user?.name || user?.fullName || '');

  const fullName = studentName.trim();
  const firstName = fullName ? fullName.split(/\s+/)[0] : 'Siswa';
  const passedQuizCount = learningHistory.filter((attempt) => attempt.passed).length;
  const masteryPercent = learningHistory.length
    ? Math.round((passedQuizCount / learningHistory.length) * 100)
    : 0;
  const averageQuizScore = learningHistory.length
    ? Math.round(learningHistory.reduce((total, attempt) => total + attempt.score, 0) / learningHistory.length)
    : 0;

  const menuItems = [
    {
      id: 'beranda',
      label: 'Beranda',
      icon: 'lucide:home',
      headerTitle: 'Beranda',
      subtitle: 'Selamat datang di ruang belajar interaktifmu',
    },
    {
      id: 'refine',
      label: 'Hearo Refine',
      icon: 'lucide:sparkles',
      headerTitle: 'Hearo Refine',
      subtitle: 'Rapikan susunan kalimat isyarat dengan analisis SPOK.',
    },
    {
      id: 'kamus',
      label: 'Kamus',
      icon: 'lucide:book-open',
      headerTitle: 'Kamus Bahasa Isyarat',
      subtitle:
        'Eksplorasi ribuan kosakata SIBI dan BISINDO dengan panduan visual...',
    },
    {
      id: 'kelas',
      label: 'Kelas',
      icon: 'lucide:users-round',
      headerTitle: 'Kelas Saya',
      subtitle: 'Gabung ke kelas dengan kode dari guru.',
    },
    {
      id: 'riwayat',
      label: 'Riwayat Belajar',
      icon: 'lucide:history',
      headerTitle: 'Riwayat Belajar',
      subtitle: 'Pantau progres materi dan hasil quiz yang telah dikerjakan',
    },
    {
      id: 'pengaturan',
      label: 'Pengaturan & Profil',
      icon: 'lucide:settings',
      headerTitle: 'Pengaturan & Profil',
      subtitle: 'Kelola informasi akun dan preferensi aksesibilitas',
    },
  ];

  const learningModules = [
    {
      id: 'kamus',
      badge: '3.200+ Kosakata',
      badgeIcon: 'lucide:book-open',
      badgeColor: 'text-[#007EDA]',
      cardBg: 'bg-gradient-to-br from-[#E0F2FE] via-[#BAE6FD] to-[#EEF4FF]',
      title: 'Kamus Isyarat Visual',
      description:
        'Cari ribuan kosakata BISINDO dan SIBI lengkap dengan video gerak lambat dan sudut pandang 360 derajat.',
      illustration: 'kamus',
    },
    {
      id: 'kelas',
      badge: 'Belajar Terintegrasi',
      badgeIcon: 'lucide:layers',
      badgeColor: 'text-[#15803D]',
      cardBg: 'bg-gradient-to-br from-[#DCFCE7] via-[#E0F2FE] to-[#F0FDF4]',
      title: 'Materi & Kuis dalam Kelas',
      description:
        'Buka kelas untuk mengakses materi belajar dan kuis yang dibagikan oleh gurumu.',
      illustration: 'materi',
    },
  ];

  const handleRefineSentence = async () => {
    const rawInput = signInput.trim();
    if (!rawInput) {
      setRefinedResult(null);
      setApiError('Masukkan susunan kata isyarat yang ingin dianalisis.');
      return;
    }

    setIsRefining(true);
    setRefinedResult(null);
    setApiError('');
    try {
      const response = await apiRequest('/validasi-spok', {
        method: 'POST',
        body: { kalimat_input: rawInput },
      });
      setRefinedResult(response.analysis);
    } catch (error) {
      setApiError(`Gagal menganalisis kalimat: ${error.message}`);
    } finally {
      setIsRefining(false);
    }
  };

  const handleCompleteQuiz = async ({ quizId, score }) => {
    const response = await apiRequest('/riwayat-belajar', {
      method: 'POST',
      body: { id_kuis: quizId, skor: score },
    });
    setLearningHistory((current) => [
      adaptLearningHistory(response.data),
      ...current,
    ]);
  };

  const handleJoinClass = async (event) => {
    event.preventDefault();
    if (!classCode.trim()) return;

    setIsJoiningClass(true);
    setApiError('');
    try {
      const response = await apiRequest('/kelas/join', {
        method: 'POST',
        body: { kode_gabung: classCode.trim().toUpperCase() },
      });
      setClasses((current) => [
        ...current.filter((item) => item.id_kelas !== response.data.id_kelas),
        response.data,
      ]);
      setSelectedClassId(String(response.data.id_kelas));
      setClassTab('stream');
      setActiveMenu('kelas');
      const [materiResponse, quizResponse] = await Promise.all([
        apiRequest('/materi'),
        apiRequest('/kuis'),
      ]);
      setMaterials((materiResponse.data || []).map(adaptMaterial));
      setQuizzes((quizResponse.data || []).map(adaptQuiz).filter((quiz) => quiz.questions.length > 0));
      setClassCode('');
    } catch (error) {
      setApiError(`Gagal bergabung ke kelas: ${error.message}`);
    } finally {
      setIsJoiningClass(false);
    }
  };

  const selectedClassMaterials = materials.filter(
    (material) => String(material.id_kelas) === selectedClassId
  );
  const selectedClassQuizzes = quizzes.filter(
    (quiz) => String(quiz.classId) === selectedClassId
  );

  return (
    <div className="min-h-screen min-w-0 bg-[#EEF4FF] flex font-sans text-[#102A43]">
      {/* ================= 1. COLLAPSIBLE SIDEBAR BIRU (#007EDA) ================= */}
      {isMobileMenuOpen && (
        <button
          type="button"
          aria-label="Tutup menu"
          onClick={() => setIsMobileMenuOpen(false)}
          className="fixed inset-0 z-30 bg-slate-950/40 md:hidden"
        />
      )}
      <aside
        className={`${
          isSidebarExpanded ? 'w-64' : 'w-20'
        } fixed md:sticky top-0 left-0 h-dvh z-40 bg-[#007EDA] text-white flex flex-col justify-between overflow-hidden transition-all duration-300 shrink-0 shadow-lg ${
          isMobileMenuOpen ? 'translate-x-0' : '-translate-x-full md:translate-x-0'
        }`}
      >
        <div className="p-4 flex-1 min-h-0 overflow-y-auto">
          {/* Logo Area */}
          <div
            className={`flex items-center ${
              isSidebarExpanded ? 'px-2 py-2' : 'justify-center py-2'
            } mb-6`}
          >
            {isSidebarExpanded ? (
              <button
                type="button"
                onClick={() => {
                  setActiveMenu('beranda');
                  setIsMobileMenuOpen(false);
                }}
                aria-label="Kembali ke Beranda"
                title="Kembali ke Beranda"
                className="cursor-pointer bg-transparent border-0 p-0"
              >
                <HearoLogo variant="transparent" className="h-9" />
              </button>
            ) : (
              <button
                type="button"
                onClick={() => {
                  setActiveMenu('beranda');
                  setIsSidebarCollapsed(false);
                  setIsMobileMenuOpen(false);
                }}
                aria-label="Kembali ke Beranda"
                title="Kembali ke Beranda"
                className="w-11 h-11 rounded-2xl bg-white/15 hover:bg-white/25 flex items-center justify-center cursor-pointer transition"
              >
                <Icon icon="lucide:ear" className="w-6 h-6 text-[#FCD34D]" />
              </button>
            )}
          </div>

          <button
            type="button"
            onClick={() => {
              if (isMobileMenuOpen) {
                setIsMobileMenuOpen(false);
              } else {
                setIsSidebarCollapsed(!isSidebarCollapsed);
              }
            }}
            title={isSidebarExpanded ? 'Tutup Menu' : 'Buka Menu'}
            aria-label={isSidebarExpanded ? 'Tutup menu' : 'Buka menu'}
            aria-expanded={isSidebarExpanded}
            className={`w-full flex items-center ${
              isSidebarExpanded
                ? 'justify-between px-4 py-2.5'
                : 'w-11 h-10 mx-auto justify-center'
            } rounded-xl bg-white/10 hover:bg-white/20 text-xs font-semibold text-white transition cursor-pointer`}
          >
            {isSidebarExpanded ? (
              <>
                <span className="flex items-center gap-2">
                  <Icon icon="lucide:chevrons-left" className="w-4 h-4" />
                  <span>Tutup Menu</span>
                </span>
                <Icon icon="lucide:chevrons-left" className="w-4 h-4 opacity-70" />
              </>
            ) : (
              <Icon icon="lucide:chevrons-right" className="w-4 h-4" />
            )}
          </button>

          {/* 6 Menu Navigasi */}
          <nav className="space-y-2">
            {menuItems.map((item) => {
              const isActive = activeMenu === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => {
                    setActiveMenu(item.id);
                    if (item.id === 'kelas') {
                      setSelectedClassId('');
                      setClassTab('stream');
                    }
                    setIsMobileMenuOpen(false);
                  }}
                  title={isSidebarCollapsed ? item.label : ''}
                  className={`w-full flex items-center ${
                    !isSidebarExpanded
                      ? 'justify-center px-0 py-3'
                      : 'gap-3.5 px-4 py-3'
                  } rounded-xl text-xs font-bold transition-all duration-200 cursor-pointer ${
                    isActive
                      ? 'bg-[#FCD34D] text-[#102A43] shadow-md'
                      : 'text-white/90 hover:bg-white/15 hover:text-white'
                  }`}
                >
                  <Icon
                    icon={item.icon}
                    className={`w-5 h-5 shrink-0 ${
                      isActive ? 'text-[#102A43]' : 'text-white'
                    }`}
                  />
                  {isSidebarExpanded && (
                    <span className="truncate">{item.label}</span>
                  )}
                </button>
              );
              })}
          </nav>
        </div>

        {/* Bagian Bawah: Keluar (selalu terlihat) */}
        <div className="p-4 border-t border-white/15 shrink-0">
          <button
            type="button"
            onClick={onLogout}
            title="Keluar"
            aria-label="Keluar"
            className={`w-full flex items-center ${
              !isSidebarExpanded
                ? 'justify-center px-0 py-2.5'
                : 'gap-3.5 px-4 py-2.5'
            } rounded-xl text-xs font-semibold text-white/90 hover:bg-white/15 hover:text-white transition cursor-pointer`}
          >
            <Icon icon="lucide:log-out" className="w-5 h-5 shrink-0" />
            {isSidebarExpanded && <span>Keluar</span>}
          </button>
        </div>
      </aside>

      {/* ================= 2. KONTEN UTAMA KANAN ================= */}
      <div className="flex-1 flex flex-col min-w-0 w-full">
       {/* Top Header Bar */}
        <header className="bg-white border-b border-slate-200/80 px-3 sm:px-5 md:px-8 py-3 sm:py-4 flex items-center justify-between gap-3 shrink-0">
          {/* Kiri: Judul & Subjudul Halaman */}
          <div className="flex items-center gap-3 min-w-0 flex-1">
            <button
              type="button"
              onClick={() => setIsMobileMenuOpen(true)}
              aria-label="Buka menu"
              aria-expanded={isMobileMenuOpen}
              className="md:hidden shrink-0 w-9 h-9 rounded-lg border border-slate-200 text-[#102A43] flex items-center justify-center"
            >
              <Icon icon="lucide:menu" className="w-5 h-5" />
            </button>
            {activeMenu === 'kelas' && selectedClassId && (
              <span className="w-1 h-10 rounded-full bg-[#007EDA] shrink-0" />
            )}

            <div className="min-w-0">
              <div className="flex items-center gap-2.5">
                <h1 className="text-base sm:text-lg md:text-xl font-extrabold text-[#102A43] leading-tight truncate">
                  {activeMenu === 'beranda' && 'Beranda'}
                  {activeMenu === 'refine' && 'Hearo Refine'}
                  {activeMenu === 'kamus' && 'Kamus Isyarat'}
                  {activeMenu === 'kelas' && (classes.find((kelas) => String(kelas.id_kelas) === selectedClassId)?.nama || 'Kelas Saya')}
                  {activeMenu === 'riwayat' && 'Riwayat Belajar'}
                  {activeMenu === 'pengaturan' && 'Pengaturan & Profil'}
                </h1>
              </div>
              <p className="hidden sm:block text-xs text-slate-500 mt-0.5 truncate">
                {activeMenu === 'beranda' &&
                  'Ringkasan aktivitas belajar dan akses cepat fitur utama'}
                {activeMenu === 'refine' &&
                  'Susun kata sesuai pola SPOK tanpa mengubah kata yang dimasukkan'}
                {activeMenu === 'kamus' &&
                  'Cari dan pelajari kosakata SIBI & BISINDO secara visual'}
                {activeMenu === 'kelas' &&
                  'Gabung ke kelas dengan kode yang diberikan oleh guru'}
                {activeMenu === 'riwayat' &&
                  'Pantau progres materi dan hasil quiz yang telah dikerjakan'}
                {activeMenu === 'pengaturan' &&
                  'Kelola informasi akun dan preferensi aksesibilitas'}
              </p>
            </div>
          </div>

          {/* Kanan: Badge Role Murid & Profil Siswa */}
          <div className="flex items-center gap-2 sm:gap-3.5 shrink-0">
            {activeMenu === 'kelas' ? (
              <span className="inline-flex items-center gap-1.5 bg-[#FCD34D] text-[#102A43] text-[10px] sm:text-xs font-extrabold px-2 sm:px-3.5 py-1.5 rounded-full shadow-2xs">
                <Icon icon="lucide:graduation-cap" className="w-3.5 h-3.5" />
                <span>Murid</span>
              </span>
            ) : (
              <span className="inline-flex items-center gap-1.5 bg-[#FCD34D] text-[#102A43] text-[10px] sm:text-xs font-extrabold px-2 sm:px-3.5 py-1.5 rounded-full shadow-2xs">
                <span className="w-1.5 h-1.5 rounded-full bg-[#102A43]" />
                <span>MURID</span>
              </span>
            )}

            <div className="h-6 w-px bg-slate-200 hidden sm:block" />

            <div className="flex items-center gap-2.5">
              <div className="relative w-8 h-8 sm:w-9 sm:h-9 rounded-full bg-[#E0F2FE] border border-[#BAE6FD] flex items-center justify-center">
                <Icon icon="noto:boy-light-skin-tone" className="w-7 h-7" />
                <span className="w-2.5 h-2.5 rounded-full bg-emerald-500 border-2 border-white absolute -bottom-0.5 -right-0.5" />
              </div>
              <span className="text-xs md:text-sm font-extrabold text-[#102A43] hidden sm:inline">
                {studentName}
              </span>
            </div>

            {activeMenu === 'kelas' && classTab === 'quiz' && (
              <Icon
                icon="solar:verified-check-bold"
                className="w-4 h-4 text-[#F59E0B] hidden md:inline ml-1"
              />
            )}
          </div>
        </header>
       {/* Isi Halaman Berdasarkan Menu Aktif */}
      <main
        className={`flex-1 overflow-y-auto ${
          activeMenu === 'kelas' && classTab === 'materi' ? 'bg-white' : 'bg-[#F3F7FC]'
        } p-4 sm:p-6 md:p-8`}
      >
        {apiError && (
          <p role="alert" className="mb-5 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-900">
            {apiError}
          </p>
        )}
        {(activeMenu === 'beranda' || activeMenu === 'refine') && (
          <>
            {activeMenu === 'beranda' && (
              <>
           {/* -------- SECTION A: BANNER SAPAAN & CAPAIAN MINGGUAN -------- */}
              <section className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-6 md:p-8 relative overflow-hidden flex flex-col md:flex-row md:items-center md:justify-between gap-6">
                <div className="absolute left-0 top-0 bottom-0 w-1.5 bg-[#007EDA]"></div>

                {/* Sisi Kiri: Sapaan & Deskripsi */}
                <div className="flex-1 space-y-3 pl-2">
                  <h2 className="text-2xl md:text-[28px] font-extrabold text-[#102A43] leading-tight">
                    Halo, {firstName}! Siap belajar
                    <br className="hidden sm:inline" /> hari ini?
                  </h2>

                  <div>
                    <span className="inline-flex items-center gap-1.5 bg-[#FCD34D] text-[#102A43] text-xs font-extrabold px-3 py-1 rounded-full">
                      <Icon icon="lucide:award" className="w-3.5 h-3.5" />
                      <span>Siswa Hearo</span>
                    </span>
                  </div>

                  <p className="text-xs md:text-sm text-slate-600 max-w-md leading-relaxed">
                    Buka kelas untuk melanjutkan materi dan kuis yang dibagikan oleh gurumu.
                  </p>
                </div>

                <div className="flex w-full shrink-0 items-center gap-4 rounded-2xl border border-slate-200/90 bg-[#F8FAFC] p-5 md:w-[355px] lg:w-[380px]">
                  <div
                    role="img"
                    aria-label={`Persentase kelulusan kuis ${masteryPercent}%`}
                    className="grid h-20 w-20 shrink-0 place-items-center rounded-full"
                    style={{
                      background: `conic-gradient(#007EDA ${masteryPercent}%, #E2E8F0 ${masteryPercent}% 100%)`,
                    }}
                  >
                    <div className="grid h-16 w-16 place-items-center rounded-full bg-white text-sm font-extrabold text-[#102A43]">
                      {masteryPercent}%
                    </div>
                  </div>
                  <div className="min-w-0 space-y-1">
                    <p className="text-xs font-bold text-[#102A43]">Capaian Kuis</p>
                    <p className="text-[11px] text-slate-500">
                      {passedQuizCount} dari {learningHistory.length} kuis lulus
                    </p>
                    <p className="text-[11px] text-slate-500">
                      Rata-rata nilai {averageQuizScore}/100
                    </p>
                    <p className="text-[11px] text-slate-500">
                      Bergabung di {classes.length} kelas
                    </p>
                  </div>
                </div>
              </section>
              </>
            )}

            {/* -------- SECTION B: HEARO REFINE STUDIO -------- */}
            {activeMenu === 'refine' && (
              <section className="space-y-4">
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                  <div>
                    <div className="flex flex-wrap items-center gap-2.5">
                      <h3 className="text-lg md:text-xl font-extrabold text-[#102A43]">
                        Hearo Refine Studio
                      </h3>
                      <span className="inline-flex items-center gap-1 bg-[#E0F2FE] border border-[#BAE6FD] text-[#007EDA] text-[11px] font-bold px-3 py-1 rounded-full">
                        <Icon icon="lucide:sparkles" className="w-3 h-3" />
                        <span>Analisis Struktur SPOK</span>
                      </span>
                    </div>
                    <p className="text-xs text-slate-500 mt-1">
                      Susun kata sesuai pola SPOK tanpa mengubah kata yang dimasukkan.
                    </p>
                  </div>

                </div>

                <div
                  className={`grid grid-cols-1 ${
                    refinedResult ? 'lg:grid-cols-2' : ''
                  } gap-6 items-stretch`}
                >
                  {/* KOLOM KIRI: CARD INPUT KALIMAT ISYARAT */}
                  <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 md:p-6 flex flex-col justify-between space-y-4">
                    <div className="space-y-4">
                      <div className="flex items-center gap-2 text-xs font-bold text-[#102A43]">
                        <Icon
                          icon="lucide:square-pen"
                          className="w-4 h-4 text-[#007EDA]"
                        />
                        <span>Input Kalimat Isyarat</span>
                      </div>

                      <div className="relative">
                        <textarea
                          rows={4}
                          value={signInput}
                          onChange={(e) => setSignInput(e.target.value)}
                          placeholder="Ketik susunan kata isyarat di sini (cth: ibu pasar pergi)..."
                          className="w-full bg-[#F8FAFC] border border-slate-200/90 rounded-xl p-4 pr-11 text-sm font-medium text-[#102A43] placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-[#007EDA]/40 focus:bg-white transition resize-none"
                        />
                        <button
                          type="button"
                          onClick={() => {
                            setSignInput('');
                            setRefinedResult(null);
                          }}
                          title="Hapus teks & reset"
                          className="absolute top-3.5 right-3.5 w-6 h-6 rounded-full bg-slate-100 hover:bg-slate-200 text-slate-400 hover:text-slate-600 flex items-center justify-center transition cursor-pointer"
                        >
                          <Icon icon="lucide:x" className="w-3.5 h-3.5" />
                        </button>
                      </div>

                      <div className="bg-[#F8FAFC] border border-slate-200/90 rounded-xl px-4 py-3 flex items-center gap-2.5">
                        <Icon
                          icon="lucide:info"
                          className="w-4 h-4 text-slate-400 shrink-0"
                        />
                        <div className="text-xs leading-relaxed">
                          <span className="text-slate-600 font-medium">
                            Format Isyarat Terdeteksi:{' '}
                          </span>
                          <span className="font-bold text-[#007EDA]">
                            {refinedResult
                              ? refinedResult.detectedFormat
                              : 'Belum dianalisis'}
                          </span>
                        </div>
                      </div>
                    </div>

                    <button
                      type="button"
                      onClick={handleRefineSentence}
                      disabled={isRefining}
                      className="w-full py-3.5 bg-[#007EDA] hover:bg-[#0066B2] disabled:opacity-60 disabled:cursor-not-allowed text-white text-sm font-bold rounded-xl shadow-sm flex items-center justify-center gap-2 transition active:scale-[0.99] cursor-pointer"
                    >
                      <Icon icon="lucide:sparkles" className="w-4 h-4" />
                      <span>{isRefining ? 'Memproses...' : 'Perbaiki Kalimat'}</span>
                    </button>
                  </div>

                  {/* KOLOM KANAN: CARD KUNING HASIL KOREKSI SPOK */}
                  {refinedResult && (
                    <div className="bg-[#FEF9C3] border border-[#FDE047] rounded-2xl shadow-xs p-5 md:p-6 flex flex-col justify-between space-y-4">
                      <div className="flex flex-wrap items-center justify-between gap-2">
                        <span className={`bg-white border text-xs font-extrabold px-3.5 py-1 rounded-full inline-flex items-center gap-1.5 shadow-2xs ${
                          refinedResult.statusBaku
                            ? 'border-emerald-400 text-emerald-600'
                            : 'border-sky-400 text-sky-700'
                        }`}>
                          <Icon
                            icon={refinedResult.statusBaku ? 'lucide:check' : 'lucide:arrow-right'}
                            className="w-3.5 h-3.5 stroke-[2.5]"
                          />
                          <span>
                            {refinedResult.statusBaku
                              ? 'Susunan sudah SPOK'
                              : 'Susunan disesuaikan ke SPOK'}
                          </span>
                        </span>

                        <span className="bg-[#FDE68A] border border-amber-300/80 text-[#92400E] text-xs font-extrabold px-3.5 py-1 rounded-full">
                        {refinedResult.message}
                        </span>
                      </div>

                      <div className="bg-[#FEFCE8]/90 border border-[#FDE047] rounded-xl p-5 space-y-3">
                        <div className="text-[11px] font-bold tracking-wider uppercase text-slate-500 flex items-center gap-2">
                          <span>INPUT ASLI:</span>
                          <span className="font-medium line-through text-slate-400 text-xs">
                            {refinedResult.original}
                          </span>
                        </div>

                        <div className="text-2xl md:text-[26px] font-extrabold text-[#102A43] tracking-tight leading-snug">
                          {refinedResult.corrected}
                        </div>

                        <div className="flex flex-wrap items-center gap-2 pt-1">
                          {refinedResult.tags.map((tag, idx) => (
                            <span
                              key={idx}
                              className={`${SPOK_TAG_COLORS[tag.role] || 'bg-slate-500'} text-white text-[11px] font-bold px-2.5 py-1 rounded-md shadow-2xs`}
                            >
                              {tag.label}
                            </span>
                          ))}
                        </div>
                      </div>

                      <div className="flex flex-wrap items-center gap-2.5 pt-0.5">
                        {refinedResult.words.map((word, idx) => (
                          <span
                            key={idx}
                            className="bg-white border border-[#FCD34D] text-[#102A43] text-xs font-extrabold px-4 py-2 rounded-lg shadow-2xs"
                          >
                            {word}
                          </span>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              </section>
            )}

            {activeMenu === 'beranda' && (
              <>
              {/* -------- SECTION C: JELAJAHI MODUL BELAJAR -------- */}
              <section className="space-y-4 pb-6">
                <div className="flex items-center justify-between">
                  <h3 className="text-lg md:text-xl font-extrabold text-[#102A43]">
                    Jelajahi Modul Belajar
                  </h3>
                  <button
                    type="button"
                    onClick={() => {
                      setSelectedClassId('');
                      setActiveMenu('kelas');
                    }}
                    className="text-xs font-bold text-[#007EDA] hover:underline inline-flex items-center gap-1 cursor-pointer"
                  >
                    <span>Lihat Semua Kurikulum</span>
                    <Icon icon="lucide:chevron-right" className="w-4 h-4" />
                  </button>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                  {learningModules.map((mod) => (
                    <div
                      key={mod.id}
                      className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 flex flex-col justify-between hover:shadow-md transition"
                    >
                      <div>
                        <div
                          className={`h-44 ${mod.cardBg} rounded-xl relative overflow-hidden p-4 flex flex-col justify-between border border-slate-100`}
                        >
                          <div className="self-start bg-white/95 backdrop-blur-xs px-3 py-1 rounded-full shadow-xs inline-flex items-center gap-1.5">
                            <Icon
                              icon={mod.badgeIcon}
                              className={`w-3.5 h-3.5 ${mod.badgeColor}`}
                            />
                            <span
                              className={`text-[11px] font-extrabold ${mod.badgeColor}`}
                            >
                              {mod.badge}
                            </span>
                          </div>

                          <div className="flex items-center justify-center my-auto">
                            {mod.illustration === 'kamus' && (
                              <div className="flex items-center gap-2 bg-white/80 px-4 py-3 rounded-2xl shadow-xs border border-white">
                                <Icon
                                  icon="noto:open-book"
                                  className="w-12 h-12"
                                />
                                <div className="grid grid-cols-3 gap-1 text-[10px] font-extrabold text-[#007EDA]">
                                  <span className="bg-[#EEF4FF] px-1.5 py-0.5 rounded">
                                    A 🤟
                                  </span>
                                  <span className="bg-[#EEF4FF] px-1.5 py-0.5 rounded">
                                    B ✋
                                  </span>
                                  <span className="bg-[#EEF4FF] px-1.5 py-0.5 rounded">
                                    C 🤏
                                  </span>
                                  <span className="bg-[#FEF9C3] px-1.5 py-0.5 rounded text-[#102A43]">
                                    SIBI
                                  </span>
                                  <span className="bg-[#FEF9C3] px-1.5 py-0.5 rounded text-[#102A43] col-span-2 text-center">
                                    BISINDO
                                  </span>
                                </div>
                              </div>
                            )}

                            {mod.illustration === 'materi' && (
                              <div className="bg-white/90 px-4 py-3 rounded-2xl shadow-xs border border-white flex items-center gap-3">
                                <Icon
                                  icon="noto:woman-teacher-light-skin-tone"
                                  className="w-12 h-12"
                                />
                                <div className="space-y-1">
                                  <div className="flex gap-1">
                                    <span className="px-2 py-0.5 rounded bg-[#007EDA] text-white text-[10px] font-bold">
                                      S
                                    </span>
                                    <span className="px-2 py-0.5 rounded bg-emerald-600 text-white text-[10px] font-bold">
                                      P
                                    </span>
                                    <span className="px-2 py-0.5 rounded bg-[#FCD34D] text-[#102A43] text-[10px] font-bold">
                                      O
                                    </span>
                                    <span className="px-2 py-0.5 rounded bg-slate-700 text-white text-[10px] font-bold">
                                      K
                                    </span>
                                  </div>
                                  <p className="text-[10px] font-semibold text-slate-600">
                                    Tata Bahasa Baku
                                  </p>
                                </div>
                              </div>
                            )}

                          </div>
                        </div>

                        <h4 className="text-base font-extrabold text-[#102A43] mt-4">
                          {mod.title}
                        </h4>
                        <p className="text-xs text-slate-500 leading-relaxed mt-2">
                          {mod.description}
                        </p>
                      </div>

                      <button
                        type="button"
                        onClick={() => {
                          setSelectedClassId('');
                          setActiveMenu(mod.id === 'kamus' ? 'kamus' : 'kelas');
                        }}
                        className="mt-5 w-full py-3 px-5 bg-[#007EDA] hover:bg-[#0066B2] text-white text-xs font-bold rounded-xl flex items-center justify-between transition cursor-pointer"
                      >
                        <span>Masuk Fitur</span>
                        <Icon icon="lucide:arrow-right" className="w-4 h-4" />
                      </button>
                    </div>
                  ))}
                </div>
              </section>
                </>
              )}
            </>
          )}

          {activeMenu === 'kamus' && <SibiDictionaryView />}

          {/* ================================================================= */}
          {/* KELAS YANG DIIKUTI DAN KODE GABUNG                               */}
          {/* ================================================================= */}
          {activeMenu === 'kelas' && (
            <section className="space-y-5">
              {!selectedClassId ? (
                <>
                  <div className="bg-white rounded-2xl border border-slate-200/80 shadow-xs p-5 md:p-7">
                    <h2 className="text-lg font-extrabold text-[#102A43]">Gabung ke kelas</h2>
                    <p className="mt-1 text-sm text-slate-500">
                      Minta kode kelas kepada guru untuk membuka materi dan kuis kelas.
                    </p>
                    <form onSubmit={handleJoinClass} className="mt-4 flex flex-col sm:flex-row gap-3">
                      <input
                        value={classCode}
                        onChange={(event) => setClassCode(event.target.value.toUpperCase())}
                        maxLength={12}
                        required
                        aria-label="Kode kelas"
                        placeholder="Masukkan kode kelas"
                        className="flex-1 rounded-xl border border-slate-300 px-4 py-3 text-sm uppercase tracking-widest focus:border-[#007EDA] focus:outline-none"
                      />
                      <button
                        type="submit"
                        disabled={isJoiningClass}
                        className="rounded-xl bg-[#007EDA] px-5 py-3 text-sm font-bold text-white disabled:opacity-60"
                      >
                        {isJoiningClass ? 'Menggabungkan...' : 'Gabung Kelas'}
                      </button>
                    </form>
                  </div>
                  <div className="grid gap-4 md:grid-cols-2">
                    {classes.map((kelas) => (
                      <button
                        type="button"
                        key={kelas.id_kelas}
                        onClick={() => {
                          setSelectedClassId(String(kelas.id_kelas));
                          setClassTab('stream');
                        }}
                        className="rounded-2xl border border-slate-200 bg-white p-5 text-left transition hover:border-[#007EDA] hover:shadow-md"
                      >
                        <h3 className="font-extrabold text-[#102A43]">{kelas.nama}</h3>
                        <p className="mt-2 text-sm text-slate-500">
                          Pengajar: {(kelas.guru || []).map((teacher) => teacher.nama).join(', ') || 'Belum ada'}
                        </p>
                        <p className="mt-1 text-xs text-slate-400">{kelas.siswa_count || 0} murid</p>
                        <span className="mt-4 inline-block text-xs font-bold text-[#007EDA]">Buka kelas →</span>
                      </button>
                    ))}
                    {classes.length === 0 && (
                      <p className="text-sm text-slate-500 md:col-span-2">
                        Kamu belum tergabung di kelas mana pun. Gabung dengan kode kelas untuk mulai melihat materi dan kuis.
                      </p>
                    )}
                  </div>
                </>
              ) : (
                <>
                  <div className="rounded-2xl border border-slate-200 bg-white p-5 md:p-7">
                    <button
                      type="button"
                      onClick={() => setSelectedClassId('')}
                      className="mb-4 text-xs font-bold text-[#007EDA] hover:underline"
                    >
                      ← Semua kelas
                    </button>
                    <h2 className="text-2xl font-extrabold text-[#102A43]">
                      {classes.find((kelas) => String(kelas.id_kelas) === selectedClassId)?.nama}
                    </h2>
                    <p className="mt-1 text-sm text-slate-500">
                      Pengajar: {(classes.find((kelas) => String(kelas.id_kelas) === selectedClassId)?.guru || [])
                        .map((teacher) => teacher.nama).join(', ')}
                    </p>
                  </div>
                  <nav
                    aria-label="Konten kelas"
                    className="flex flex-wrap gap-2 rounded-2xl border border-slate-200 bg-white p-2 shadow-xs"
                  >
                    {[
                      ['stream', 'Stream', 'lucide:layout-list', null],
                      ['materi', 'Materi', 'lucide:book-open', selectedClassMaterials.length],
                      ['quiz', 'Kuis', 'lucide:clipboard-check', selectedClassQuizzes.length],
                    ].map(([tab, label, icon, count]) => (
                      <button
                        type="button"
                        key={tab}
                        onClick={() => setClassTab(tab)}
                        aria-current={classTab === tab ? 'page' : undefined}
                        className={`inline-flex min-w-[112px] flex-1 items-center justify-center gap-2 rounded-xl px-4 py-3 text-xs font-bold transition ${
                          classTab === tab ? 'bg-[#007EDA] text-white shadow-sm' : 'text-slate-600 hover:bg-[#EEF4FF]'
                        }`}
                      >
                        <Icon icon={icon} className="h-4 w-4" />
                        {label}
                        {count !== null && (
                          <span className={`rounded-full px-2 py-0.5 text-[10px] ${
                            classTab === tab ? 'bg-white/20 text-white' : 'bg-slate-100 text-slate-500'
                          }`}>
                            {count}
                          </span>
                        )}
                      </button>
                    ))}
                  </nav>
                  {classTab === 'stream' && (
                    <div className="grid items-start gap-5 lg:grid-cols-2">
                      <section className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-xs">
                        <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
                          <div className="flex items-center gap-3">
                            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#EEF4FF] text-[#007EDA]">
                              <Icon icon="lucide:book-open" className="h-4 w-4" />
                            </span>
                            <div>
                              <h3 className="text-sm font-extrabold text-[#102A43]">Materi</h3>
                              <p className="text-[11px] text-slate-500">Bahan belajar kelas</p>
                            </div>
                          </div>
                          <span className="rounded-full bg-[#EEF4FF] px-2.5 py-1 text-[11px] font-bold text-[#007EDA]">
                            {selectedClassMaterials.length}
                          </span>
                        </div>
                        <div className="space-y-2 p-4">
                          {selectedClassMaterials.slice(0, 3).map((material) => (
                            <button
                              type="button"
                              key={material.id}
                              onClick={() => setClassTab('materi')}
                              className="flex w-full items-start gap-3 rounded-xl border border-slate-100 p-3 text-left transition hover:border-[#BAE6FD] hover:bg-[#F8FBFF]"
                            >
                              <Icon icon="lucide:file-text" className="mt-0.5 h-4 w-4 shrink-0 text-[#007EDA]" />
                              <span className="min-w-0">
                                <strong className="block truncate text-xs text-[#102A43]">{material.title}</strong>
                                <span className="mt-1 block text-[10px] text-slate-500">{material.publishedAt}</span>
                              </span>
                            </button>
                          ))}
                          {!selectedClassMaterials.length && (
                            <p className="rounded-xl bg-slate-50 p-4 text-xs text-slate-500">Belum ada materi di kelas ini.</p>
                          )}
                          {selectedClassMaterials.length > 0 && (
                            <button
                              type="button"
                              onClick={() => setClassTab('materi')}
                              className="mt-1 w-full rounded-lg py-2 text-xs font-bold text-[#007EDA] hover:bg-[#EEF4FF]"
                            >
                              Lihat semua materi
                            </button>
                          )}
                        </div>
                      </section>

                      <section className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-xs">
                        <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
                          <div className="flex items-center gap-3">
                            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-amber-50 text-amber-600">
                              <Icon icon="lucide:clipboard-check" className="h-4 w-4" />
                            </span>
                            <div>
                              <h3 className="text-sm font-extrabold text-[#102A43]">Kuis</h3>
                              <p className="text-[11px] text-slate-500">Evaluasi pemahaman</p>
                            </div>
                          </div>
                          <span className="rounded-full bg-amber-50 px-2.5 py-1 text-[11px] font-bold text-amber-700">
                            {selectedClassQuizzes.length}
                          </span>
                        </div>
                        <div className="space-y-2 p-4">
                          {selectedClassQuizzes.slice(0, 3).map((quiz) => (
                            <button
                              type="button"
                              key={quiz.id}
                              onClick={() => setClassTab('quiz')}
                              className="flex w-full items-start gap-3 rounded-xl border border-slate-100 p-3 text-left transition hover:border-amber-200 hover:bg-amber-50/40"
                            >
                              <Icon icon="lucide:circle-help" className="mt-0.5 h-4 w-4 shrink-0 text-amber-600" />
                              <span className="min-w-0">
                                <strong className="block truncate text-xs text-[#102A43]">{quiz.title}</strong>
                                <span className="mt-1 block text-[10px] text-slate-500">{quiz.questions.length} soal</span>
                              </span>
                            </button>
                          ))}
                          {!selectedClassQuizzes.length && (
                            <p className="rounded-xl bg-slate-50 p-4 text-xs text-slate-500">Belum ada kuis di kelas ini.</p>
                          )}
                          {selectedClassQuizzes.length > 0 && (
                            <button
                              type="button"
                              onClick={() => setClassTab('quiz')}
                              className="mt-1 w-full rounded-lg py-2 text-xs font-bold text-amber-700 hover:bg-amber-50"
                            >
                              Lihat semua kuis
                            </button>
                          )}
                        </div>
                      </section>
                    </div>
                  )}
                  {classTab === 'materi' && (
                    <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-xs md:p-8">
                      <StudentMateriView materials={selectedClassMaterials} liveData />
                    </div>
                  )}
                  {classTab === 'quiz' && (
                    <StudentQuizView initialQuizzes={selectedClassQuizzes} onComplete={handleCompleteQuiz} />
                  )}
                </>
              )}
            </section>
          )}

          {/* ================================================================= */}
          {/* MENU 5: RIWAYAT BELAJAR                                           */}
          {/* ================================================================= */}
          {activeMenu === 'riwayat' && (
            <StudentRiwayatView recentAttempts={learningHistory} liveData />
          )}

          {/* ================================================================= */}
          {/* MENU 6: PENGATURAN & PROFIL                                       */}
          {/* ================================================================= */}
          {activeMenu === 'pengaturan' && (
            <StudentProfilView
              user={{ ...user, name: studentName }}
              connectedParents={connectedParents}
              enrolledClasses={classes}
              onUpdateProfile={(updated) => setStudentName(updated.fullName)}
            />
          )}
        </main>


      </div>

    </div>
  );
}