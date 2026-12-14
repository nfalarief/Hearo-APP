<?php

namespace App\Services;

/**
 * Penganalisis kalimat isyarat sederhana menjadi pola SPOK
 * (Subjek - Predikat - Objek - Keterangan).
 *
 * Prinsip:
 * - Kata tidak diubah/ditambah/dihapus, hanya diurutkan ulang.
 * - Setiap kata diberi peran S / P / O / K.
 * - Urutan baku: S - P - O - K (K tempat lebih dulu, lalu cara, lalu waktu).
 * - Kalimat tanya dan kalimat perintah tidak dibalik urutannya.
 */
class SpokSentenceAnalyzer
{
    private const PRONOUNS = [
        'saya', 'aku', 'kamu', 'anda', 'engkau', 'kau', 'dia', 'ia', 'beliau',
        'kami', 'kita', 'mereka', 'kalian', 'gue', 'gua', 'lo', 'lu',
        'siapa', 'siapakah',
    ];

    private const PERSON_NOUNS = [
        'ibu', 'ayah', 'bapak', 'papa', 'mama', 'mamak', 'emak', 'abang',
        'kakak', 'adik', 'nenek', 'kakek', 'opa', 'oma', 'paman', 'om',
        'bibi', 'tante', 'saudara', 'sepupu', 'teman', 'sahabat', 'guru',
        'murid', 'siswa', 'siswi', 'anak', 'bayi', 'orang', 'pria', 'wanita',
        'laki-laki', 'perempuan', 'petani', 'nelayan', 'pedagang', 'dokter',
        'perawat', 'polisi', 'tentara', 'sopir', 'pilot', 'tukang', 'penjual',
        'pembeli', 'penulis', 'pembaca', 'pemain', 'penyanyi', 'penari',
    ];

    private const DETERMINERS = [
        'ini', 'itu', 'tersebut', 'tadi', 'begini', 'begitu', 'sang', 'si',
        'para', 'semua', 'seluruh', 'setiap', 'tiap', 'seorang', 'seekor',
        'sebuah', 'sebutir', 'suatu', 'beberapa', 'banyak', 'sedikit',
    ];

    private const POSSESSIVES = ['ku', 'mu', 'nya'];

    private const NUMBER_WORDS = [
        'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh', 'delapan',
        'sembilan', 'sepuluh', 'sebelas', 'dua belas', 'puluh', 'ratus',
        'ribu', 'juta', 'pertama', 'kedua', 'ketiga',
    ];

    private const AUXILIARIES = [
        'sedang', 'akan', 'sudah', 'telah', 'belum', 'tidak', 'tak', 'bukan',
        'mau', 'ingin', 'hendak', 'harus', 'wajib', 'bisa', 'dapat', 'mampu',
        'pernah', 'masih', 'juga', 'sangat', 'amat', 'paling', 'lebih',
        'kurang', 'terlalu', 'cukup', 'hampir', 'nyaris', 'hanya', 'saja',
        'pun', 'mesti', 'perlu', 'boleh', 'sempat', 'kembali', 'lagi',
        'terus', 'sambil', 'agar', 'supaya', 'biar', 'tengah', 'sering',
        'selalu', 'segera', 'kadang', 'jarang', 'biasanya', 'memang',
        'tentu', 'pasti', 'mungkin', 'sebaiknya', 'seharusnya', 'justru',
        'malah', 'bahkan', 'cuma', 'rupanya', 'ternyata', 'konon', 'sekali',
        'mari', 'ayo', 'tolong', 'silakan', 'silahkan', 'harap', 'coba',
        'mohon', 'jangan',
    ];

    private const CONJUNCTIONS = [
        'dan', 'serta', 'lalu', 'kemudian', 'tetapi', 'tapi', 'namun',
        'karena', 'sebab', 'bahwa', 'yang', 'kalau', 'jika', 'bila',
        'ketika', 'saat', 'setelah', 'sebelum', 'meskipun', 'walaupun',
        'walau', 'sambil', 'sehingga', 'maka', 'atau', 'ataupun', 'asalkan',
        'sementara', 'sedangkan', 'melainkan', 'padahal', 'seandainya',
        'andaikan', 'asal',
    ];

    private const PREPOSITIONS = [
        'di', 'ke', 'dari', 'pada', 'untuk', 'dengan', 'sejak', 'sampai',
        'bagi', 'tentang', 'kepada', 'terhadap', 'oleh', 'menuju', 'melalui',
        'seperti', 'tanpa', 'hingga', 'selama', 'dekat', 'sekitar', 'antara',
        'demi', 'per', 'secara', 'sebagai', 'berupa', 'sepanjang', 'seberang',
        'seputar', 'menjelang', 'seusai', 'mengenai', 'sebelum', 'sesudah',
        'setelah', 'sambil', 'karena', 'sebab',
    ];

    private const LOCATIVE_NOUNS = [
        'atas', 'bawah', 'depan', 'belakang', 'samping', 'kiri', 'kanan',
        'tengah', 'dalam', 'luar', 'ujung', 'pinggir', 'pojok', 'sudut',
    ];

    private const TIME_WORDS = [
        'sekarang', 'kemarin', 'besok', 'tadi', 'nanti', 'lusa', 'pagi',
        'siang', 'sore', 'malam', 'subuh', 'petang', 'hari', 'minggu',
        'pekan', 'bulan', 'tahun', 'tanggal', 'jam', 'pukul', 'senin',
        'selasa', 'rabu', 'kamis', 'jumat', 'sabtu', 'januari', 'februari',
        'maret', 'april', 'mei', 'juni', 'juli', 'agustus', 'september',
        'oktober', 'november', 'desember', 'dulu', 'dahulu', 'sebentar',
        'kini', 'kadang', 'lama', 'sementara', 'akhir', 'awal',
        'pertengahan', 'kapan', 'bilamana',
    ];

    private const TIME_QUALIFIERS = [
        'ini', 'itu', 'tadi', 'lalu', 'depan', 'kemarin', 'besok', 'nanti',
        'berikutnya', 'sekarang', 'pagi', 'siang', 'sore', 'malam',
    ];

    private const PLACE_WORDS = [
        'rumah', 'sekolah', 'kelas', 'pasar', 'kantor', 'perpustakaan',
        'toko', 'taman', 'lapangan', 'jalan', 'kota', 'desa', 'kampung',
        'bandung', 'jakarta', 'surabaya', 'medan', 'semarang', 'yogyakarta',
        'bali', 'pantai', 'gunung', 'sungai', 'masjid', 'gereja', 'pura',
        'klinik', 'warung', 'restoran', 'kantin', 'gedung', 'ruang',
        'halaman', 'kamar', 'dapur', 'teras', 'bengkel', 'sawah', 'kebun',
        'ladang', 'terminal', 'stasiun', 'bandara', 'pelabuhan', 'apotek',
        'laboratorium', 'aula', 'musala', 'mushola', 'tempat', 'sana',
        'sini', 'situ', 'mana', 'indonesia', 'malaysia', 'singapura',
    ];

    private const QUESTION_ADVERBS = [
        'bagaimana', 'mengapa', 'kenapa', 'berapa', 'manakah', 'bagaimanakah',
    ];

    private const STATE_PREDICATES = [
        'sakit', 'sehat', 'senang', 'sedih', 'marah', 'takut', 'lapar',
        'haus', 'lelah', 'capek', 'besar', 'kecil', 'tinggi', 'rendah',
        'bagus', 'baik', 'buruk', 'cantik', 'tampan', 'pintar', 'bodoh',
        'rajin', 'malas', 'cepat', 'lambat', 'dingin', 'panas', 'sejuk',
        'ramai', 'sepi', 'bersih', 'kotor', 'mahal', 'murah', 'enak',
        'manis', 'asin', 'pahit', 'asam', 'pedas', 'sibuk', 'siap',
        'benar', 'salah', 'penting', 'sulit', 'mudah', 'berat', 'ringan',
        'kuat', 'lemah', 'kaya', 'miskin', 'bahagia', 'gembira', 'bugar',
        'segar', 'wangi', 'licin', 'keras', 'lembut', 'terang', 'gelap',
        'ramah', 'jujur', 'sopan', 'kasar', 'telat', 'hadir', 'hilang',
        'mati', 'hidup', 'lahir', 'diam', 'tenang', 'ribut', 'bising',
        'ada', 'berada', 'adalah', 'ialah', 'merupakan', 'baru', 'lama',
        'merah', 'biru', 'hijau', 'kuning', 'putih', 'hitam', 'coklat',
        'ungu', 'pink', 'abu', 'indah', 'menarik', 'luas', 'sempit',
        'panjang', 'pendek', 'tebal', 'tipis', 'lebar', 'sempit', 'jauh',
        'dekat', 'dalam', 'dangkal', 'tinggi', 'rendah', 'gemuk', 'kurus',
        'rajin', 'malas', 'berani', 'takut', 'malu', 'bangga', 'kecewa',
        'sedih', 'gembira', 'riang', 'ceria', 'ramah', 'galak', 'jinak',
        'liar', 'segar', 'basi', 'busuk', 'harum', 'wangi', 'hambar',
        'gurih', 'krispi', 'lembut', 'kasar', 'halus', 'licin', 'kesat',
    ];

    /** Kata kerja dasar (bentuk dasar, tanpa imbuhan). */
    private const VERB_ROOTS = [
        'ambil', 'ajar', 'angkat', 'antar', 'baca', 'bawa', 'beli', 'beri',
        'bicara', 'bilang', 'buat', 'buka', 'bungkus', 'cari', 'cat', 'cuci',
        'datang', 'dengar', 'gambar', 'goreng', 'hapus', 'ikut', 'jahit',
        'jual', 'jalan', 'jawab', 'jemput', 'kirim', 'kunjung', 'lari',
        'lempar', 'lihat', 'lukis', 'main', 'makan', 'mandi', 'masak',
        'minta', 'minum', 'nyanyi', 'panggil', 'pakai', 'pegang', 'pel',
        'potong', 'pukul', 'pulang', 'renang', 'sapu', 'sentuh', 'simpan',
        'siram', 'tanam', 'tari', 'taruh', 'tanya', 'tembak', 'tendang',
        'terima', 'tidur', 'tulis', 'tunggu', 'tutup', 'temu', 'kerja',
        'tinggal', 'duduk', 'diri', 'bangun', 'terbang', 'lompat', 'kembali',
        'tiba', 'berangkat', 'lewat', 'masuk', 'keluar', 'naik', 'turun',
        'bantu', 'perbaiki', 'pinjam', 'bayar', 'belanja', 'tanak', 'pancing',
        'tangkap', 'angkat', 'gendong', 'gosok', 'lipat', 'rebus', 'bakar',
        'panggang', 'telan', 'kunyah', 'buang', 'tarik', 'dorong', 'tunjuk',
        'hubungi', 'undang', 'temani', 'dampingi', 'bimbing', 'didik',
        'latih', 'ajak', 'larang', 'izinkan', 'tolak', 'tolong', 'suruh',
        'sewa', 'setrika', 'jemur', 'petik', 'panen', 'milik', 'punya',
        'berasal', 'terletak', 'terdiri', 'memiliki', 'mempunyai',
        'menggunakan', 'membutuhkan', 'menyukai', 'mencintai', 'menyayangi',
        'tinggal', 'menginap', 'berlibur', 'berkumpul', 'bersantai',
        'beristirahat', 'istirahat', 'berbaring', 'jongkok', 'melompat',
        'menyelam', 'mendaki', 'berlayar', 'menyanyi', 'menari', 'mengajar',
        'menyuruh', 'meminta', 'melarang', 'mengizinkan', 'menolong',
        'memperbaiki', 'membersihkan', 'merapikan', 'menjelaskan',
        'menceritakan', 'mendengarkan', 'memperhatikan', 'mengingat',
        'melupakan', 'mengetahui', 'mengerti', 'memahami', 'berpikir',
        'berkata', 'berbicara', 'bertanya', 'menjawab', 'menyapa',
        'memanggil', 'mengunjungi', 'menemui', 'menemukan', 'membawa',
        'mengambil', 'memberi', 'mengirim', 'menerima', 'menyimpan',
        'memegang', 'menyentuh', 'menendang', 'melempar', 'memukul',
        'menyapu', 'menanam', 'menggambar', 'melukis', 'menjahit',
        'memotong', 'menyiram', 'menonton', 'menunggu', 'menjemput',
        'membaca', 'menulis', 'melihat', 'mendengar', 'membeli', 'membuat',
        'memasak', 'mencuci', 'mencari', 'memakai', 'meminjam', 'membantu',
        'membuka', 'menutup', 'bekerja', 'berjalan', 'berlari', 'bernyanyi',
        'berenang', 'bermain', 'belajar', 'menangis', 'tertawa', 'tersenyum',
        'berteriak', 'nonton', 'tangis', 'tawa', 'senyum', 'teriak',
        'pergi', 'suka', 'benci', 'cinta', 'sayang', 'butuh',
    ];

    private const INTRANSITIVE_ROOTS = [
        'pergi', 'datang', 'pulang', 'berangkat', 'tiba', 'duduk', 'diri',
        'bangun', 'tidur', 'jalan', 'lari', 'main', 'belajar', 'kerja',
        'tinggal', 'terbang', 'lompat', 'renang', 'lewat', 'masuk',
        'keluar', 'naik', 'turun', 'tangis', 'tawa', 'senyum', 'teriak',
        'mandi', 'jatuh', 'tumbuh', 'mati', 'hidup', 'lahir', 'bangkit',
        'menginap', 'berlibur', 'berkumpul', 'bersantai', 'istirahat',
        'berbaring', 'jongkok', 'menyelam', 'mendaki', 'berlayar',
        'menangis', 'tertawa', 'tersenyum', 'berteriak', 'menari',
        'bernyanyi', 'menyanyi', 'berjalan', 'berlari', 'bermain',
        'bekerja', 'berenang',
    ];

    private const TRANSITIVE_ROOTS = [
        'ambil', 'angkat', 'antar', 'baca', 'bawa', 'beli', 'beri', 'buat',
        'bungkus', 'cari', 'cat', 'cuci', 'dengar', 'gambar', 'goreng',
        'hapus', 'ikut', 'jahit', 'jual', 'jawab', 'jemput', 'kirim',
        'kunjung', 'lempar', 'lihat', 'lukis', 'makan', 'masak', 'minta',
        'minum', 'panggil', 'pakai', 'pegang', 'potong', 'pukul', 'sapu',
        'sentuh', 'simpan', 'siram', 'tanam', 'taruh', 'tanya', 'tembak',
        'tendang', 'terima', 'tulis', 'tutup', 'temu', 'bantu', 'perbaiki',
        'pinjam', 'bayar', 'belanja', 'tanak', 'pancing', 'tangkap',
        'gendong', 'gosok', 'lipat', 'rebus', 'bakar', 'panggang', 'telan',
        'kunyah', 'buang', 'tarik', 'dorong', 'tunjuk', 'hubungi', 'undang',
        'temani', 'dampingi', 'bimbing', 'didik', 'latih', 'ajak', 'larang',
        'izinkan', 'tolak', 'tolong', 'suruh', 'sewa', 'setrika', 'jemur',
        'petik', 'panen', 'milik', 'punya', 'memiliki', 'mempunyai',
        'menggunakan', 'membutuhkan', 'menyukai', 'mencintai', 'menyayangi',
        'bersih', 'rapi', 'jelas', 'cerita', 'dengar', 'lihat', 'ingat',
        'lupa', 'tahu', 'mengerti', 'paham', 'pikir',
    ];

    public function analyze(string $sentence): array
    {
        $trimmed = trim($sentence);

        if ($trimmed === '') {
            return [
                'original' => $sentence,
                'corrected' => '',
                'detectedFormat' => '-',
                'pattern' => '-',
                'statusBaku' => false,
                'message' => 'Kalimat belum diisi.',
                'unsurHilang' => 'Kalimat kosong',
                'missing' => ['Subjek', 'Predikat'],
                'tags' => [],
                'words' => [],
            ];
        }

        [$tokens, $suffix] = $this->tokenize($trimmed);
        $norm = array_map(fn (string $token): string => $this->normalizeToken($token), $tokens);
        $total = count($norm);

        $role = [];
        $used = [];
        $contextGroups = [];
        $predicateIndexes = [];
        $predicateWord = null;
        $hasPredicate = false;

        $isQuestion = $this->detectQuestion($tokens, $norm, $suffix);
        $isImperative = $this->detectImperative($norm);
        $predicateCore = $this->findPredicateIndex($norm, $tokens);

        if ($predicateCore !== null) {
            $hasPredicate = true;
            $predicateWord = $norm[$predicateCore];
            $predicateIndexes = $this->resolvePredicateRun($norm, $predicateCore);
            $pStart = min($predicateIndexes);
            $pEnd = max($predicateIndexes);
            $isState = $this->isStatePredicate($predicateWord);

            $this->collectLeadingContext($norm, $tokens, $pStart, $isState, $contextGroups, $used);

            $subject = $this->resolveSubjectBefore($norm, $tokens, $pStart, $used, $isState);

            if ($subject === []) {
                $subject = $this->resolveSubjectAfter($norm, $tokens, $predicateCore, $pEnd, $isState);
            }

            foreach ($subject as $index) {
                $role[$index] = 'S';
                $used[$index] = true;
            }

            // Kata bantu di depan predikat ikut predikat (mis. "tidak saya suka").
            for ($index = 0; $index < $total; $index++) {
                if (! empty($used[$index]) || in_array($index, $predicateIndexes, true)) {
                    continue;
                }

                if (! $this->isAuxiliary($norm[$index])) {
                    continue;
                }

                if ($index < $pStart || $index === $pEnd + 1) {
                    $predicateIndexes[] = $index;
                }
            }

            sort($predicateIndexes);

            foreach ($predicateIndexes as $index) {
                $role[$index] = 'P';
                $used[$index] = true;
            }

            $this->collectContextGroups($norm, $tokens, $role, $used, $contextGroups, $predicateIndexes, $isState);
            $this->syncContextRoles($role, $contextGroups);
            $this->assignObjects($norm, $role, $used);
        } else {
            [$subject, $nominalPredicate, $leadingGroups] = $this->resolveNominalPredicate($norm, $tokens, $used, $contextGroups);

            foreach ($subject as $index) {
                $role[$index] = 'S';
                $used[$index] = true;
            }

            if ($nominalPredicate !== []) {
                $hasPredicate = true;

                foreach ($nominalPredicate as $index) {
                    if (! isset($role[$index])) {
                        $role[$index] = 'P';
                        $used[$index] = true;
                    }
                }

                $predicateWord = $norm[$nominalPredicate[0]];
            } else {
                // Frasa preposisional di awal bisa menjadi predikat
                // (mis. "Di mana buku itu?").
                foreach ($leadingGroups as $group) {
                    $isOnlyPredicate = true;
                    foreach ($group['indexes'] as $index) {
                        if (! isset($role[$index]) && ! empty($used[$index])) {
                            $isOnlyPredicate = false;
                        }
                    }

                    if ($isOnlyPredicate && $this->contextTypeOf($norm, $group['indexes']) === 'tempat') {
                        foreach ($group['indexes'] as $index) {
                            if (! isset($role[$index])) {
                                $role[$index] = 'P';
                                $used[$index] = true;
                                $hasPredicate = true;
                            }
                        }

                        if (isset($role[$group['indexes'][0]]) && $role[$group['indexes'][0]] === 'P') {
                            $predicateWord = $norm[$group['indexes'][0]];
                        }
                        break;
                    }
                }
            }

            $this->syncContextRoles($role, $contextGroups);
            $this->assignObjects($norm, $role, $used);
        }

        $orderedIndexes = ($isQuestion || $isImperative)
            ? range(0, $total - 1)
            : $this->orderIndexes($role, $contextGroups, $total);

        $correctedTokens = $this->applySentenceCase($tokens, $norm, $orderedIndexes);
        $corrected = implode(' ', $correctedTokens).$suffix;

        $originalFormat = $this->formatRoles($role, range(0, $total - 1));
        $correctedFormat = $this->formatRoles($role, $orderedIndexes);

        $missing = $this->findMissing($norm, $role, $predicateWord, $hasPredicate, $isImperative, $isQuestion, $contextGroups !== []);
        $isStandard = $orderedIndexes === range(0, $total - 1);
        $statusBaku = $isStandard && $hasPredicate && $missing === [];

        if (! $hasPredicate) {
            $message = 'Predikat belum terdeteksi.';
        } elseif ($isQuestion) {
            $message = 'Kalimat tanya terdeteksi.';
        } elseif ($isImperative) {
            $message = 'Kalimat perintah terdeteksi (subjek tersirat).';
        } elseif ($isStandard && $missing === []) {
            $message = 'Susunan kata sudah sesuai SPOK.';
        } elseif ($isStandard) {
            $message = 'Urutan sudah benar, tetapi ada unsur yang belum lengkap.';
        } else {
            $message = 'Urutan kata disesuaikan ke pola S-P-O-K.';
        }

        return [
            'original' => $sentence,
            'corrected' => $corrected,
            'detectedFormat' => $originalFormat,
            'pattern' => $correctedFormat,
            'statusBaku' => $statusBaku,
            'message' => $message,
            'unsurHilang' => $this->buildUnsurHilang($statusBaku, $missing),
            'missing' => $missing,
            'tags' => $this->buildTags($tokens, $role, $contextGroups, $orderedIndexes),
            'words' => $correctedTokens,
        ];
    }

    /**
     * @return array{0: array<int, string>, 1: string}
     */
    private function tokenize(string $sentence): array
    {
        $suffix = '';

        if (preg_match('/[\p{P}\p{S}]+$/u', $sentence, $matches) === 1) {
            $suffix = $matches[0];
            $sentence = mb_substr($sentence, 0, mb_strlen($sentence) - mb_strlen($suffix));
        }

        $tokens = preg_split('/\s+/u', trim($sentence), -1, PREG_SPLIT_NO_EMPTY) ?: [];

        return [$tokens, $suffix];
    }

    private function normalizeToken(string $token): string
    {
        $clean = preg_replace('/^[\p{P}\p{S}]+|[\p{P}\p{S}]+$/u', '', $token) ?? $token;

        return mb_strtolower($clean);
    }

    /**
     * @param  array<int, string>  $tokens
     * @param  array<int, string>  $norm
     * @param  array<int>  $orderedIndexes
     * @return array<int, string>
     */
    private function applySentenceCase(array $tokens, array $norm, array $orderedIndexes): array
    {
        $result = [];

        // Hanya ubah kapitalisasi bila pengurutan ulang menggeser kata pertama.
        // Kalimat yang kata pertamanya tidak berpindah dibiarkan apa adanya.
        $keepsFirstWord = ($orderedIndexes[0] ?? null) === 0;

        foreach ($orderedIndexes as $position => $index) {
            $token = $tokens[$index];
            $first = mb_substr($token, 0, 1);

            if (! preg_match('/\p{L}/u', $first)) {
                $result[] = $token;

                continue;
            }

            if ($position === 0 && ! $keepsFirstWord) {
                $token = mb_strtoupper($first).mb_substr($token, 1);
            } elseif ($index === 0 && $position !== 0 && $this->isCommonWord($norm[$index] ?? '')) {
                $token = mb_strtolower($first).mb_substr($token, 1);
            }

            $result[] = $token;
        }

        return $result;
    }

    private function detectQuestion(array $tokens, array $norm, string $suffix): bool
    {
        if (str_contains($suffix, '?')) {
            return true;
        }

        foreach ([0, 1] as $index) {
            if (! isset($norm[$index])) {
                continue;
            }

            if ($this->isQuestionAdverb($norm[$index]) || in_array($norm[$index], ['siapa', 'siapakah', 'mana', 'apa', 'apakah'], true)) {
                return true;
            }
        }

        return false;
    }

    private function detectImperative(array $norm): bool
    {
        if ($norm === []) {
            return false;
        }

        $markers = ['tolong', 'silakan', 'silahkan', 'mari', 'ayo', 'jangan', 'harap', 'coba', 'mohon'];

        if (in_array($norm[0], $markers, true)) {
            return true;
        }

        return count($norm) > 1 && in_array($norm[1], $markers, true) && $this->isPronoun($norm[0]);
    }

    private function findPredicateIndex(array $tokens, array $originalTokens): ?int
    {
        $best = null;
        $bestScore = 0;

        foreach ($tokens as $index => $word) {
            if (! $this->isPredicate($word)) {
                continue;
            }

            $score = $this->predicateScore($tokens, $originalTokens, $index, $word);

            if ($score > $bestScore) {
                $bestScore = $score;
                $best = $index;
            }
        }

        return $bestScore >= 5 ? $best : null;
    }

    private function predicateScore(array $tokens, array $originalTokens, int $index, string $word): int
    {
        $total = count($tokens);
        $kind = $this->classifyPredicate($word);
        $score = $kind === 'verb' ? 15 : 5;
        $previous = $tokens[$index - 1] ?? null;
        $next = $tokens[$index + 1] ?? null;

        if ($index === $total - 1) {
            if ($kind === 'state') {
                $score += 3;
            }
        }

        if ($next !== null && ($this->isDeterminer($next) || in_array($next, self::POSSESSIVES, true) || $this->isPronoun($next))) {
            $score -= 4;
        }

        if ($this->isPlaceWord($word)
            && $next !== null
            && ($this->isDeterminer($next) || in_array($next, self::POSSESSIVES, true))) {
            $score -= 6;
        } elseif ($this->isPlaceWord($word) && ! $this->isVerbRoot($word)) {
            $score -= 3;
        }

        if ($this->isTimeWord($word) && $next !== null && $this->isNumber($next)) {
            $score -= 20;
        }

        if ($kind === 'verb'
            && ! $this->isInflectedVerb($word)
            && $previous !== null
            && $this->isNounLike($previous)
            && ! $this->isPersonNoun($previous)
            && ! $this->isPronoun($previous)) {
            $score -= 6;
        }

        return $score;
    }

    private function classifyPredicate(string $word): ?string
    {
        if ($this->inList($word, self::STATE_PREDICATES)) {
            return 'state';
        }

        if ($this->inList($word, self::VERB_ROOTS)) {
            return 'verb';
        }

        $candidates = $this->baseCandidates($word);

        foreach ($candidates as $candidate) {
            if (in_array($candidate, self::VERB_ROOTS, true)) {
                return 'verb';
            }
        }

        foreach ($candidates as $candidate) {
            if (in_array($candidate, self::STATE_PREDICATES, true)) {
                return 'state';
            }
        }

        return null;
    }

    private function isInflectedVerb(string $word): bool
    {
        $prefixes = ['memper', 'diper', 'menge', 'meng', 'meny', 'mem', 'men', 'ber', 'bel', 'be', 'ter', 'di', 'me', 'pe'];

        foreach ($prefixes as $prefix) {
            if (str_starts_with($word, $prefix) && mb_strlen($word) > mb_strlen($prefix) + 1) {
                return true;
            }
        }

        return str_ends_with($word, 'kan') || str_ends_with($word, 'i');
    }

    private function isNounLike(string $word): bool
    {
        if ($word === '' || $this->isPredicate($word) || $this->isAuxiliary($word)) {
            return false;
        }

        if ($this->isPreposition($word) || $this->isConjunction($word) || $this->isDeterminer($word)) {
            return false;
        }

        return true;
    }

    /**
     * @return array<int>
     */
    private function resolvePredicateRun(array $norm, int $core): array
    {
        $total = count($norm);
        $start = $core;

        while ($start > 0 && $this->isAuxiliary($norm[$start - 1])) {
            $start--;
        }

        $allowState = $this->isStatePredicate($norm[$core]) || $this->isIntransitive($norm[$core]);
        $end = $core;

        while ($end < $total - 1) {
            $next = $norm[$end + 1];

            if ($this->isAuxiliary($next)) {
                $end++;

                continue;
            }

            if ($this->isPredicate($next)
                && ! $this->isTimeWord($next)
                && ! $this->isPlaceWord($next)
                && (! $this->isStatePredicate($next) || $allowState)) {
                $end++;

                continue;
            }

            break;
        }

        return range($start, $end);
    }

    /**
     * Keterangan yang berada sebelum predikat (waktu/tempat/pertanyaan).
     *
     * @param  array<int, array{type: string, indexes: array<int>}>  $groups
     * @param  array<int, bool>  $used
     */
    private function collectLeadingContext(array $norm, array $tokens, int $pStart, bool $isState, array &$groups, array &$used): void
    {
        $index = 0;

        while ($index < $pStart) {
            $word = $norm[$index];

            if ($this->isAuxiliary($word)) {
                $index++;

                continue;
            }

            if ($this->isTimeGroupStart($norm, $index)) {
                $group = $this->collectTimeGroup($norm, $index, $used);

                if (max($group) + 1 >= $pStart) {
                    break;
                }

                $this->pushGroup($groups, $used, 'waktu', $group);
                $index = max($group) + 1;

                continue;
            }

            if ($this->isQuestionAdverb($word)) {
                $this->pushGroup($groups, $used, 'lain', [$index]);
                $index++;

                continue;
            }

            if ($this->isPreposition($word)) {
                $group = $this->collectPrepositionGroup($norm, $tokens, $index, $used, true);
                $this->pushGroup($groups, $used, $this->contextTypeOf($norm, $group), $group);
                $index = max($group) + 1;

                continue;
            }

            if (! $isState
                && $this->isPlaceWord($word)
                && ! $this->isDeterminer($norm[$index + 1] ?? '')
                && $this->hasPersonOrPronounBetween($norm, $tokens, $index + 1, $pStart)) {
                $this->pushGroup($groups, $used, 'tempat', [$index]);
                $index++;

                continue;
            }

            break;
        }
    }

    /**
     * @param  array<int, string>  $role
     * @param  array<int, bool>  $used
     * @param  array<int, array{type: string, indexes: array<int>}>  $groups
     * @param  array<int>  $predicateIndexes
     */
    private function collectContextGroups(array $norm, array $tokens, array $role, array &$used, array &$groups, array $predicateIndexes, bool $isState): void
    {
        $total = count($norm);
        $pStart = $predicateIndexes === [] ? PHP_INT_MAX : min($predicateIndexes);
        $pEnd = $predicateIndexes === [] ? PHP_INT_MAX : max($predicateIndexes);
        $isIntransitive = $this->runIsIntransitive($norm, $predicateIndexes);
        $isTransitive = $this->runIsTransitive($norm, $predicateIndexes);

        for ($index = 0; $index < $total; $index++) {
            if (! empty($used[$index])) {
                continue;
            }

            $word = $norm[$index];

            if ($this->isTimeGroupStart($norm, $index)) {
                // Kata waktu yang langsung mengikuti predikat sering menjadi
                // bagian frasa ("makan malam", "bangun pagi"), bukan keterangan.
                if ($index === $pEnd + 1
                    && $isTransitive
                    && in_array($word, ['pagi', 'siang', 'sore', 'malam', 'subuh', 'petang'], true)) {
                    continue;
                }

                $group = $this->collectTimeGroup($norm, $index, $used);
                $this->pushGroup($groups, $used, 'waktu', $group);

                continue;
            }

            if ($this->isQuestionAdverb($word)) {
                $this->pushGroup($groups, $used, 'lain', [$index]);

                continue;
            }

            if ($this->isPreposition($word)) {
                $group = $this->collectPrepositionGroup($norm, $tokens, $index, $used, false);
                $this->pushGroup($groups, $used, $this->contextTypeOf($norm, $group), $group);

                continue;
            }

            if ($this->isPredicate($word)
                && $this->isIntransitive($word)
                && ! in_array($index, $predicateIndexes, true)
                && $index > $pEnd) {
                // Kata kerja gerak kedua menjadi keterangan cara
                // (mis. "pergi naik motor", "pergi jalan kaki").
                $group = [$index];
                $next = $index + 1;

                while ($next < $total
                    && empty($used[$next])
                    && ! $this->isPreposition($norm[$next])
                    && ! $this->isConjunction($norm[$next])
                    && ! $this->isPredicate($norm[$next])
                    && ! $this->isTimeGroupStart($norm, $next)) {
                    $group[] = $next;
                    $next++;
                }

                $this->pushGroup($groups, $used, 'cara', $group);

                continue;
            }

            if ($this->isPlaceWord($word)
                && ($index < $pStart || $isState || $isIntransitive)) {
                $group = [$index];
                $next = $index + 1;

                while ($next < $total
                    && empty($used[$next])
                    && $this->isPlaceWord($norm[$next])
                    && ! $this->isPreposition($norm[$next])
                    && ! $this->isPredicate($norm[$next])) {
                    $group[] = $next;
                    $next++;
                }

                $this->pushGroup($groups, $used, 'tempat', $group);

                continue;
            }

            if ($this->isAuxiliary($word)) {
                $this->pushGroup($groups, $used, 'lain', [$index]);
            }
        }
    }

    private function runIsIntransitive(array $norm, array $predicateIndexes): bool
    {
        foreach ($predicateIndexes as $index) {
            if ($this->isIntransitive($norm[$index])) {
                return true;
            }
        }

        return false;
    }

    private function runIsTransitive(array $norm, array $predicateIndexes): bool
    {
        foreach ($predicateIndexes as $index) {
            if ($this->isTransitive($norm[$index])) {
                return true;
            }
        }

        return false;
    }

    /**
     * @param  array<int, array{type: string, indexes: array<int>}>  $groups
     * @param  array<int, bool>  $used
     * @param  array<int>  $indexes
     */
    private function pushGroup(array &$groups, array &$used, string $type, array $indexes): void
    {
        if ($indexes === []) {
            return;
        }

        $groups[] = ['type' => $type, 'indexes' => array_values($indexes)];

        foreach ($indexes as $index) {
            $used[$index] = true;
        }
    }

    /**
     * @param  array<int, bool>  $used
     * @return array<int>
     */
    private function collectTimeGroup(array $norm, int $start, array $used): array
    {
        $total = count($norm);
        $indexes = [$start];

        for ($index = $start + 1; $index < $total; $index++) {
            if (! empty($used[$index])) {
                break;
            }

            $word = $norm[$index];

            if ($this->isTimeWord($word)
                || in_array($word, self::TIME_QUALIFIERS, true)
                || $this->isNumber($word)) {
                $indexes[] = $index;

                continue;
            }

            break;
        }

        return $indexes;
    }

    private function isTimeGroupStart(array $norm, int $index): bool
    {
        if (! isset($norm[$index])) {
            return false;
        }

        if ($this->isTimeWord($norm[$index])) {
            return true;
        }

        return $this->isNumber($norm[$index])
            && isset($norm[$index + 1])
            && $this->isTimeWord($norm[$index + 1]);
    }

    /**
     * @param  array<int, bool>  $used
     * @return array<int>
     */
    private function collectPrepositionGroup(array $norm, array $tokens, int $start, array $used, bool $stopAtPerson): array
    {
        $total = count($norm);
        $prep = $norm[$start];
        $allowVerb = in_array($prep, ['untuk', 'bagi', 'agar', 'supaya', 'biar', 'demi', 'dengan', 'tanpa', 'secara', 'seperti', 'sebagai', 'sebelum', 'sesudah', 'setelah', 'sambil', 'karena', 'sebab'], true);
        $keepPerson = in_array($prep, ['untuk', 'bagi', 'dengan', 'terhadap', 'kepada', 'oleh', 'sebagai', 'tentang', 'mengenai'], true);
        $indexes = [$start];

        for ($index = $start + 1; $index < $total; $index++) {
            if (! empty($used[$index])) {
                break;
            }

            $word = $norm[$index];

            if ($this->isConjunction($word) || $this->isPreposition($word)) {
                break;
            }

            if ($this->isTimeGroupStart($norm, $index) && ! $allowVerb) {
                break;
            }

            if ($this->isPredicate($word) && ! $this->isStatePredicate($word) && ! $allowVerb) {
                break;
            }

            if ($stopAtPerson
                && ! $keepPerson
                && ($this->isPronoun($word) || $this->isPersonNoun($word) || $this->looksLikeProperNoun($tokens, $norm, $index))) {
                break;
            }

            $indexes[] = $index;
        }

        return $indexes;
    }

    /**
     * @param  array<int>  $indexes
     */
    private function contextTypeOf(array $norm, array $indexes): string
    {
        $words = array_map(fn (int $index): string => $norm[$index], $indexes);
        $prep = $words[0] ?? '';

        if (in_array($prep, ['sejak', 'sampai', 'hingga', 'selama', 'menjelang', 'seusai', 'sebelum', 'sesudah', 'setelah'], true)) {
            return 'waktu';
        }

        if (in_array($prep, ['sambil'], true)) {
            return 'cara';
        }

        if (in_array($prep, ['karena', 'sebab'], true)) {
            return 'lain';
        }

        if (in_array($prep, ['untuk', 'bagi', 'agar', 'supaya', 'biar', 'demi'], true)) {
            return 'tujuan';
        }

        if (in_array($prep, ['dengan', 'tanpa', 'secara', 'seperti', 'sebagai'], true)) {
            return 'cara';
        }

        if (in_array($prep, ['tentang', 'terhadap', 'mengenai', 'oleh'], true)) {
            return 'lain';
        }

        if (array_intersect($words, self::TIME_WORDS) !== []) {
            return 'waktu';
        }

        if (array_intersect($words, self::PLACE_WORDS) !== [] || $prep === 'pada') {
            return 'tempat';
        }

        if (in_array($prep, ['di', 'ke', 'dari', 'menuju', 'melalui', 'dekat', 'sekitar', 'sepanjang', 'seberang', 'antara'], true)) {
            return 'tempat';
        }

        return 'lain';
    }

    /**
     * @param  array<int, bool>  $used
     * @param  array<int, array{type: string, indexes: array<int>}>  $groups
     * @return array{0: array<int>, 1: array<int>, 2: array<int, array{type: string, indexes: array<int>}>}
     */
    private function resolveNominalPredicate(array $norm, array $tokens, array &$used, array &$groups): array
    {
        $total = count($norm);
        $index = 0;

        while ($index < $total && $this->isTimeGroupStart($norm, $index)) {
            $group = $this->collectTimeGroup($norm, $index, $used);

            if (max($group) + 1 >= $total) {
                break;
            }

            $this->pushGroup($groups, $used, 'waktu', $group);
            $index = max($group) + 1;
        }

        while ($index < $total && $this->isQuestionAdverb($norm[$index])) {
            $this->pushGroup($groups, $used, 'lain', [$index]);
            $index++;
        }

        $leadingGroups = [];

        if ($index < $total && $this->isPreposition($norm[$index])) {
            $leadingGroups[] = [
                'type' => 'tempat',
                'indexes' => $this->collectPrepositionGroup($norm, $tokens, $index, $used, true),
            ];
            $index = max($leadingGroups[0]['indexes']) + 1;

            while ($index < $total && $this->isQuestionAdverb($norm[$index])) {
                $this->pushGroup($groups, $used, 'lain', [$index]);
                $index++;
            }
        }

        $subject = [];

        if ($index < $total) {
            $subject = $this->collectNominalSubject($norm, $index, $total);
            $index = $subject === [] ? $index : max($subject) + 1;
        }

        $rest = [];

        for ($cursor = $index; $cursor < $total; $cursor++) {
            if (empty($used[$cursor])) {
                $rest[] = $cursor;
            }
        }

        if ($leadingGroups !== []) {
            if ($rest !== []) {
                $this->pushGroup($groups, $used, 'tempat', $leadingGroups[0]['indexes']);
            } else {
                // Frasa preposisional menjadi predikat.
                return [$subject, $leadingGroups[0]['indexes'], $groups];
            }
        }

        if ($rest !== []) {
            if ($this->isAllTimeGroup($norm, $rest)) {
                $this->pushGroup($groups, $used, 'waktu', $rest);

                return [$subject, [], $groups];
            }

            return [$subject, $rest, $groups];
        }

        return [$subject, [], $groups];
    }

    /**
     * @param  array<int>  $indexes
     * @return array<int>
     */
    private function collectNominalSubject(array $norm, int $start, int $total): array
    {
        $first = $norm[$start];
        $indexes = [$start];

        if ($this->isPronoun($first)) {
            return $indexes;
        }

        $index = $start + 1;

        if ($this->isDeterminer($first)
            && $index < $total
            && ! $this->isPreposition($norm[$index])
            && ! $this->isTimeWord($norm[$index])) {
            $indexes[] = $index;
            $index++;
        }

        while ($index < $total) {
            $word = $norm[$index];

            if ($this->isDeterminer($word)
                || in_array($word, self::POSSESSIVES, true)
                || $this->isNumber($word)
                || ($this->isStatePredicate($word) && ! $this->isTimeWord($word))) {
                $indexes[] = $index;
                $index++;

                continue;
            }

            break;
        }

        return $indexes;
    }

    /**
     * @param  array<int>  $indexes
     */
    private function isAllTimeGroup(array $norm, array $indexes): bool
    {
        foreach ($indexes as $index) {
            $word = $norm[$index];

            if (! $this->isTimeWord($word)
                && ! in_array($word, self::TIME_QUALIFIERS, true)
                && ! $this->isNumber($word)) {
                return false;
            }
        }

        return true;
    }

    /**
     * @param  array<int, bool>  $used
     * @return array<int>
     */
    private function resolveSubjectBefore(array $norm, array $tokens, int $pStart, array $used, bool $isState): array
    {
        $range = [];

        for ($index = 0; $index < $pStart; $index++) {
            if (! empty($used[$index]) || $this->isAuxiliary($norm[$index])) {
                continue;
            }

            $range[] = $index;
        }

        if ($range === []) {
            return [];
        }

        if ($isState) {
            return $range;
        }

        $pronouns = array_values(array_filter($range, fn (int $index): bool => $this->isPronoun($norm[$index])));

        if ($pronouns !== []) {
            $pronoun = end($pronouns);
            $position = array_search($pronoun, $range, true);

            if ($position !== false && $position > 0) {
                $previous = $range[$position - 1];

                if ($this->isPersonNoun($norm[$previous]) || $this->looksLikeProperNoun($tokens, $norm, $previous)) {
                    return [$previous, $pronoun];
                }
            }

            return [$pronoun];
        }

        // Subjek gabungan: "Ani dan Budi bermain bola".
        foreach ($range as $index) {
            if (in_array($norm[$index], ['dan', 'serta', 'atau'], true)) {
                return $range;
            }
        }

        $persons = [];

        foreach ($range as $index) {
            if ($this->isPersonNoun($norm[$index]) || $this->looksLikeProperNoun($tokens, $norm, $index)) {
                $persons[] = $index;
            }
        }

        if ($persons !== []) {
            $person = end($persons);
            $position = array_search($person, $range, true);
            $subject = [$person];

            for ($cursor = $position + 1; $cursor < count($range); $cursor++) {
                $index = $range[$cursor];
                $word = $norm[$index];

                if ($this->isDeterminer($word)
                    || in_array($word, self::POSSESSIVES, true)
                    || ($this->isStatePredicate($word) && ! $this->isTimeWord($word))) {
                    $subject[] = $index;

                    continue;
                }

                break;
            }

            return $subject;
        }

        return $range;
    }

    /**
     * @return array<int>
     */
    private function resolveSubjectAfter(array $norm, array $tokens, int $predicateCore, int $pEnd, bool $isState): array
    {
        $total = count($norm);
        $range = [];

        for ($index = $pEnd + 1; $index < $total; $index++) {
            $range[] = $index;
        }

        if ($range === []) {
            return [];
        }

        if ($isState) {
            $subject = [];

            foreach ($range as $index) {
                $word = $norm[$index];

                if ($this->isTimeGroupStart($norm, $index) || $this->isPreposition($word) || $this->isConjunction($word)) {
                    break;
                }

                if ($this->isAuxiliary($word)) {
                    break;
                }

                $subject[] = $index;
            }

            if ($subject === [] && $this->isTimeGroupStart($norm, $range[0])) {
                return $this->collectTimeGroup($norm, $range[0], []);
            }

            return $subject;
        }

        $pronouns = array_values(array_filter($range, fn (int $index): bool => $this->isPronoun($norm[$index])));

        if ($pronouns !== []) {
            $pronoun = $pronouns[0];
            $position = array_search($pronoun, $range, true);

            if ($position !== false && $position > 0) {
                $previous = $range[$position - 1];

                if ($this->isPersonNoun($norm[$previous]) || $this->looksLikeProperNoun($tokens, $norm, $previous)) {
                    return [$previous, $pronoun];
                }
            }

            return [$pronoun];
        }

        $persons = [];

        foreach ($range as $index) {
            if ($this->isPersonNoun($norm[$index]) || $this->looksLikeProperNoun($tokens, $norm, $index)) {
                $persons[] = $index;
            }
        }

        if ($persons !== []) {
            $person = $persons[0];
            $position = array_search($person, $range, true);
            $subject = [$person];

            for ($cursor = $position + 1; $cursor < count($range); $cursor++) {
                $index = $range[$cursor];
                $word = $norm[$index];

                if ($this->isDeterminer($word)
                    || in_array($word, self::POSSESSIVES, true)
                    || ($this->isStatePredicate($word) && ! $this->isTimeWord($word))) {
                    $subject[] = $index;

                    continue;
                }

                break;
            }

            return $subject;
        }

        // Kalimat pasif: kata benda pertama setelah predikat adalah subjek.
        if (str_starts_with($norm[$predicateCore], 'di') && $this->isInflectedVerb($norm[$predicateCore])) {
            foreach ($range as $index) {
                $word = $norm[$index];

                if ($this->isPreposition($word) || $this->isTimeGroupStart($norm, $index) || $this->isConjunction($word)) {
                    continue;
                }

                if ($this->isAuxiliary($word)) {
                    continue;
                }

                return [$index];
            }
        }

        return [];
    }

    /**
     * @param  array<int, bool>  $used
     * @return array<int>
     */
    private function hasPersonOrPronounBetween(array $norm, array $tokens, int $start, int $end): bool
    {
        for ($index = $start; $index < $end; $index++) {
            if ($this->isPronoun($norm[$index])
                || $this->isPersonNoun($norm[$index])
                || $this->looksLikeProperNoun($tokens, $norm, $index)) {
                return true;
            }
        }

        return false;
    }

    /**
     * @param  array<int, string>  $role
     * @param  array<int, array{type: string, indexes: array<int>}>  $contextGroups
     */
    private function syncContextRoles(array &$role, array $contextGroups): void
    {
        foreach ($contextGroups as $group) {
            foreach ($group['indexes'] as $index) {
                if (! isset($role[$index])) {
                    $role[$index] = 'K';
                }
            }
        }
    }

    /**
     * @param  array<int, string>  $role
     * @param  array<int, bool>  $used
     */
    private function assignObjects(array $norm, array &$role, array &$used): void
    {
        $total = count($norm);
        $orphans = [];

        for ($index = 0; $index < $total; $index++) {
            if (! empty($used[$index])) {
                continue;
            }

            $word = $norm[$index];

            if ($word === '' || $this->isConjunction($word)) {
                $orphans[] = $index;

                continue;
            }

            $role[$index] = 'O';
            $used[$index] = true;
        }

        foreach ($orphans as $index) {
            $neighbourRole = $this->findNeighbourRole($role, $index, $total);
            $role[$index] = $neighbourRole ?? 'O';
            $used[$index] = true;
        }

        for ($index = 0; $index < $total; $index++) {
            if (! isset($role[$index]) && empty($used[$index])) {
                $role[$index] = 'O';
            }
        }
    }

    /**
     * @param  array<int, string>  $role
     * @param  array<int, array{type: string, indexes: array<int>}>  $contextGroups
     * @return array<int>
     */
    private function orderIndexes(array $role, array $contextGroups, int $total): array
    {
        $ordered = [];

        foreach (['S', 'P', 'O'] as $roleName) {
            for ($index = 0; $index < $total; $index++) {
                if (($role[$index] ?? null) === $roleName) {
                    $ordered[] = $index;
                }
            }
        }

        $priority = ['tempat' => 0, 'cara' => 1, 'tujuan' => 2, 'lain' => 3, 'waktu' => 4];
        $contextGroups = array_values($contextGroups);
        usort($contextGroups, function (array $a, array $b) use ($priority): int {
            return ($priority[$a['type']] ?? 9) <=> ($priority[$b['type']] ?? 9);
        });

        foreach ($contextGroups as $group) {
            $indexes = $group['indexes'];
            sort($indexes);

            foreach ($indexes as $index) {
                if (! in_array($index, $ordered, true)) {
                    $ordered[] = $index;
                }
            }
        }

        for ($index = 0; $index < $total; $index++) {
            if (! in_array($index, $ordered, true)) {
                $ordered[] = $index;
            }
        }

        return $ordered;
    }

    /**
     * @param  array<int, string>  $role
     * @param  array<int>  $indexes
     */
    private function formatRoles(array $role, array $indexes): string
    {
        $pattern = [];

        foreach ($indexes as $index) {
            $roleName = $role[$index] ?? null;

            if ($roleName !== null && end($pattern) !== $roleName) {
                $pattern[] = $roleName;
            }
        }

        return $pattern === [] ? '-' : implode('-', $pattern);
    }

    /**
     * @param  array<string>  $norm
     * @param  array<int, string>  $role
     * @return array<int, string>
     */
    private function findMissing(array $norm, array $role, ?string $predicateWord, bool $hasPredicate, bool $isImperative, bool $isQuestion, bool $hasContext): array
    {
        $missing = [];

        if (! $isImperative && ! in_array('S', $role, true)) {
            $missing[] = 'Subjek';
        }

        if (! $hasPredicate) {
            $missing[] = 'Predikat';
        }

        if ($hasPredicate
            && $predicateWord !== null
            && ! $hasContext
            && ! $isImperative
            && ! $isQuestion
            && ! in_array('O', $role, true)
            && $this->isTransitive($predicateWord)
            && ! $this->isStatePredicate($predicateWord)) {
            $missing[] = 'Objek';
        }

        return $missing;
    }

    /**
     * @param  array<int, string>  $tokens
     * @param  array<int, string>  $role
     * @param  array<int, array{type: string, indexes: array<int>}>  $contextGroups
     * @param  array<int>  $orderedIndexes
     * @return array<int, array{role: string, label: string}>
     */
    private function buildTags(array $tokens, array $role, array $contextGroups, array $orderedIndexes): array
    {
        $tags = [];

        foreach (['S', 'P', 'O'] as $roleName) {
            $words = [];

            foreach ($orderedIndexes as $index) {
                if (($role[$index] ?? null) === $roleName) {
                    $words[] = $tokens[$index];
                }
            }

            if ($words !== []) {
                $tags[] = ['role' => $roleName, 'label' => $roleName.': '.implode(' ', $words)];
            }
        }

        $priority = ['tempat' => 0, 'cara' => 1, 'tujuan' => 2, 'lain' => 3, 'waktu' => 4];
        $contextGroups = array_values($contextGroups);
        usort($contextGroups, function (array $a, array $b) use ($priority): int {
            return ($priority[$a['type']] ?? 9) <=> ($priority[$b['type']] ?? 9);
        });

        foreach ($contextGroups as $group) {
            $words = array_map(fn (int $index): string => $tokens[$index], $group['indexes']);

            if ($words !== []) {
                $tags[] = ['role' => 'K', 'label' => 'K: '.implode(' ', $words)];
            }
        }

        return $tags;
    }

    private function buildUnsurHilang(bool $isStandard, array $missing): string
    {
        if ($isStandard && $missing === []) {
            return 'Susunan kata sudah sesuai SPOK';
        }

        if ($missing !== []) {
            return mb_substr('Belum ada unsur: '.implode(', ', $missing), 0, 50);
        }

        return 'Urutan kata disesuaikan ke SPOK';
    }

    /**
     * @param  array<int, string>  $role
     */
    private function findNeighbourRole(array $role, int $index, int $total): ?string
    {
        for ($previous = $index - 1; $previous >= 0; $previous--) {
            if (isset($role[$previous])) {
                return $role[$previous];
            }
        }

        for ($next = $index + 1; $next < $total; $next++) {
            if (isset($role[$next])) {
                return $role[$next];
            }
        }

        return null;
    }

    private function isPredicate(string $word): bool
    {
        return $this->classifyPredicate($word) !== null;
    }

    private function isStatePredicate(string $word): bool
    {
        if ($this->isPreposition($word) || $this->isLocativeNoun($word)) {
            return false;
        }

        return $this->inList($word, self::STATE_PREDICATES);
    }

    private function isVerbRoot(string $word): bool
    {
        return $this->inList($word, self::VERB_ROOTS);
    }

    private function isTransitive(string $word): bool
    {
        if ($this->inList($word, self::TRANSITIVE_ROOTS)) {
            return true;
        }

        foreach ($this->baseCandidates($word) as $candidate) {
            if (in_array($candidate, self::TRANSITIVE_ROOTS, true)) {
                return true;
            }
        }

        return false;
    }

    private function isIntransitive(string $word): bool
    {
        if ($this->inList($word, self::INTRANSITIVE_ROOTS)) {
            return true;
        }

        foreach ($this->baseCandidates($word) as $candidate) {
            if (in_array($candidate, self::INTRANSITIVE_ROOTS, true)) {
                return true;
            }
        }

        return false;
    }

    private function isPronoun(string $word): bool
    {
        return in_array($word, self::PRONOUNS, true);
    }

    private function isPersonNoun(string $word): bool
    {
        return $this->inList($word, self::PERSON_NOUNS);
    }

    private function isDeterminer(string $word): bool
    {
        return in_array($word, self::DETERMINERS, true);
    }

    private function isNumber(string $word): bool
    {
        return in_array($word, self::NUMBER_WORDS, true) || ctype_digit($word);
    }

    private function isAuxiliary(string $word): bool
    {
        return $this->inList($word, self::AUXILIARIES);
    }

    private function isConjunction(string $word): bool
    {
        return in_array($word, self::CONJUNCTIONS, true);
    }

    private function isPreposition(string $word): bool
    {
        return in_array($word, self::PREPOSITIONS, true);
    }

    private function isQuestionAdverb(string $word): bool
    {
        return in_array($word, self::QUESTION_ADVERBS, true);
    }

    private function isTimeWord(string $word): bool
    {
        return $this->inList($word, self::TIME_WORDS);
    }

    private function isPlaceWord(string $word): bool
    {
        return $this->inList($word, self::PLACE_WORDS);
    }

    private function isLocativeNoun(string $word): bool
    {
        return in_array($word, self::LOCATIVE_NOUNS, true);
    }

    /**
     * @param  array<int, string>  $list
     */
    private function inList(string $word, array $list): bool
    {
        if (in_array($word, $list, true)) {
            return true;
        }

        foreach (['nya', 'ku', 'mu'] as $suffix) {
            if (str_ends_with($word, $suffix) && mb_strlen($word) > mb_strlen($suffix) + 2) {
                $base = mb_substr($word, 0, mb_strlen($word) - mb_strlen($suffix));

                if (in_array($base, $list, true)) {
                    return true;
                }
            }
        }

        return false;
    }

    /**
     * @param  array<int, string>  $tokens
     * @param  array<int, string>  $norm
     */
    private function looksLikeProperNoun(array $tokens, array $norm, int $index): bool
    {
        if ($index <= 0 || ! isset($tokens[$index])) {
            return false;
        }

        $original = $tokens[$index];
        $first = mb_substr($original, 0, 1);

        if ($first === '' || ! preg_match('/\p{L}/u', $first)) {
            return false;
        }

        if (mb_strtoupper($first) !== $first) {
            return false;
        }

        return ! $this->isCommonWord($norm[$index] ?? '');
    }

    private function isCommonWord(string $word): bool
    {
        foreach ([
            self::PRONOUNS, self::PERSON_NOUNS, self::DETERMINERS, self::AUXILIARIES,
            self::CONJUNCTIONS, self::PREPOSITIONS, self::TIME_WORDS, self::PLACE_WORDS,
            self::STATE_PREDICATES, self::VERB_ROOTS, self::QUESTION_ADVERBS,
            self::LOCATIVE_NOUNS,
        ] as $list) {
            if (in_array($word, $list, true)) {
                return true;
            }
        }

        return false;
    }

    /**
     * @return array<int, string>
     */
    private function baseCandidates(string $word): array
    {
        $candidates = [$word];

        foreach (['nya', 'ku', 'mu'] as $suffix) {
            if (str_ends_with($word, $suffix) && mb_strlen($word) > mb_strlen($suffix) + 2) {
                $candidates[] = mb_substr($word, 0, mb_strlen($word) - mb_strlen($suffix));
            }
        }

        $prefixes = ['memper', 'diper', 'menge', 'meng', 'meny', 'mem', 'men', 'ber', 'bel', 'be', 'ter', 'di', 'me'];
        $suffixes = ['kan', 'an', 'i', 'nya', 'lah', 'kah', 'pun'];

        foreach ($prefixes as $prefix) {
            if (! str_starts_with($word, $prefix) || mb_strlen($word) <= mb_strlen($prefix) + 1) {
                continue;
            }

            $rest = mb_substr($word, mb_strlen($prefix));
            $candidates[] = $rest;
            $bases = [$rest];

            foreach ($suffixes as $suffix) {
                if (str_ends_with($rest, $suffix) && mb_strlen($rest) > mb_strlen($suffix) + 1) {
                    $base = mb_substr($rest, 0, mb_strlen($rest) - mb_strlen($suffix));
                    $candidates[] = $base;
                    $bases[] = $base;
                }
            }

            $nasals = match ($prefix) {
                'mem' => ['p', 'm', 'b', 'f', 'v'],
                'men' => ['t', 'n', 'd', 'c', 'j', 's', 'z'],
                'meng' => ['k', 'g', 'h'],
                'meny' => ['s'],
                'ber', 'be' => ['r'],
                default => [],
            };

            foreach ($bases as $base) {
                if (! $this->startsWithVowel($base)) {
                    continue;
                }

                foreach ($nasals as $sound) {
                    $candidates[] = $sound.$base;
                }
            }
        }

        return array_values(array_unique($candidates));
    }

    private function startsWithVowel(string $word): bool
    {
        return in_array(mb_substr($word, 0, 1), ['a', 'i', 'u', 'e', 'o'], true);
    }
}
