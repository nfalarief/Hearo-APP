<?php

namespace App\Services;

/**
 * Penganalisis kalimat isyarat sederhana menjadi pola SPOK
 * (Subjek - Predikat - Objek - Keterangan).
 *
 * Prinsip:
 * - Kata tidak diubah/ditambah/dihapus, hanya diurutkan ulang.
 * - Setiap kata diberi peran S / P / O / K.
 * - Urutan baku: S - P - O - K (K tempat lebih dulu, lalu K waktu).
 */
class SpokSentenceAnalyzer
{
    private const PRONOUNS = [
        'saya', 'aku', 'kamu', 'anda', 'dia', 'ia', 'kami', 'kita',
        'mereka', 'beliau', 'kalian',
    ];

    private const DETERMINERS = [
        'ini', 'itu', 'tersebut', 'tadi', 'begitu', 'sang', 'si', 'para',
        'semua', 'setiap', 'seorang', 'sebuah', 'sebuah', 'seekor',
    ];

    private const POSSESSIVES = ['ku', 'mu', 'nya'];

    private const AUXILIARIES = [
        'sedang', 'akan', 'sudah', 'telah', 'belum', 'tidak', 'bukan',
        'jangan', 'mau', 'ingin', 'harus', 'bisa', 'dapat', 'pernah',
        'masih', 'juga', 'sangat', 'sering', 'selalu', 'segera', 'hampir',
        'nyaris', 'hanya', 'saja', 'pun', 'mesti', 'perlu', 'boleh',
        'mampu', 'sempat', 'kembali', 'lagi', 'terus', 'sambil', 'agar',
        'supaya', 'biar', 'tengah', 'baru',
    ];

    private const CONJUNCTIONS = [
        'dan', 'serta', 'lalu', 'kemudian', 'tetapi', 'tapi', 'namun',
        'karena', 'sebab', 'bahwa', 'yang', 'kalau', 'jika', 'ketika',
        'saat', 'setelah', 'sebelum', 'meskipun', 'walaupun', 'sambil',
        'sehingga', 'maka', 'atau',
    ];

    private const PREPOSITIONS = [
        'di', 'ke', 'dari', 'pada', 'untuk', 'dengan', 'sejak', 'sampai',
        'dalam', 'atas', 'bawah', 'depan', 'belakang', 'samping', 'antara',
        'bagi', 'tentang', 'kepada', 'terhadap', 'oleh', 'menuju', 'melalui',
        'seperti', 'tanpa', 'hingga', 'selama', 'dekat', 'sekitar',
    ];

    private const TIME_WORDS = [
        'sekarang', 'kemarin', 'besok', 'tadi', 'nanti', 'lusa', 'pagi',
        'siang', 'sore', 'malam', 'subuh', 'hari', 'minggu', 'bulan',
        'tahun', 'tanggal', 'jam', 'pukul', 'senin', 'selasa', 'rabu',
        'kamis', 'jumat', 'sabtu', 'januari', 'februari', 'maret', 'april',
        'mei', 'juni', 'juli', 'agustus', 'september', 'oktober', 'november',
        'desember', 'dulu', 'sebentar', 'kini', 'kadang', 'lama', 'sementara',
    ];

    private const PLACE_WORDS = [
        'rumah', 'sekolah', 'kelas', 'pasar', 'kantor', 'perpustakaan',
        'toko', 'taman', 'lapangan', 'jalan', 'kota', 'desa', 'kampung',
        'bandung', 'jakarta', 'surabaya', 'medan', 'semarang', 'yogyakarta',
        'bali', 'pantai', 'gunung', 'sungai', 'masjid', 'gereja', 'pura',
        'klinik', 'warung', 'restoran', 'kantin', 'gedung', 'ruang', 'halaman',
        'kamar', 'dapur', 'teras', 'bengkel', 'sawah', 'kebun', 'ladang',
        'terminal', 'stasiun', 'bandara', 'pelabuhan', 'apotek', 'laboratorium',
        'perpustakaan', 'aula', 'musala', 'mushola', 'tempat', 'sana', 'sini',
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
        'ada', 'berada', 'adalah', 'ialah', 'merupakan',
    ];

    /** Kata kerja dasar (bentuk dasar, tanpa imbuhan). */
    private const PREDICATE_ROOTS = [
        'ajar', 'ambil', 'baca', 'bawa', 'beli', 'beri', 'bicara', 'bilang',
        'buat', 'buka', 'bungkus', 'cari', 'cat', 'cuci', 'datang', 'dengar',
        'gambar', 'goreng', 'hapus', 'ikut', 'jahit', 'jual', 'jalan', 'jawab',
        'jemput', 'kirim', 'kunjung', 'lari', 'lempar', 'lihat', 'lukis',
        'main', 'makan', 'mandi', 'masak', 'minta', 'minum', 'nyanyi',
        'panggil', 'pakai', 'pegang', 'pel', 'potong', 'pukul', 'pulang',
        'renang', 'sapu', 'sentuh', 'simpan', 'siram', 'tanam', 'tari',
        'taruh', 'tanya', 'tembak', 'tendang', 'terima', 'tidur', 'tulis',
        'tunggu', 'tutup', 'temu', 'kerja', 'tinggal', 'duduk', 'diri',
        'bangun', 'terbang', 'lompat', 'bersih', 'kembali', 'tiba',
        'berangkat', 'lewat', 'masuk', 'keluar', 'naik', 'turun', 'antar',
        'bantu', 'perbaiki', 'betulkan', 'pinjam', 'bayar', 'belanja',
        'berenang', 'bermain', 'belajar', 'membaca', 'menulis', 'melihat',
        'mendengar', 'membeli', 'membuat', 'memasak', 'mencuci', 'mencari',
        'memakai', 'meminjam', 'membawa', 'membantu', 'memperbaiki',
        'membuka', 'menutup', 'mengambil', 'memberi', 'mengirim',
        'menerima', 'menyimpan', 'memegang', 'menyentuh', 'menendang',
        'melempar', 'memukul', 'menyapu', 'menanam', 'menyanyi', 'menari',
        'menggambar', 'melukis', 'menjahit', 'memotong', 'menyiram',
        'bekerja', 'berjalan', 'berlari', 'bernyanyi', 'menonton',
        'menunggu', 'menjawab', 'bertanya', 'memanggil', 'menjemput',
        'mengunjungi', 'menemui', 'menemukan', 'tangis', 'tawa', 'senyum',
        'teriak', 'nonton', 'menangis', 'tertawa', 'tersenyum',
        'berteriak', 'menyanyi', 'menari', 'mengajar', 'menyuruh',
        'meminta', 'melarang', 'mengizinkan', 'menolong', 'menolong',
        'pergi', 'suka', 'benci', 'cinta', 'sayang', 'butuh',
    ];

    private const INTRANSITIVE_PREDICATES = [
        'pergi', 'datang', 'pulang', 'berangkat', 'tiba', 'duduk', 'diri',
        'bangun', 'tidur', 'jalan', 'lari', 'main', 'belajar', 'kerja',
        'tinggal', 'terbang', 'lompat', 'renang', 'lewat', 'masuk',
        'keluar', 'naik', 'turun', 'tangis', 'tawa', 'senyum', 'teriak',
        'mandi', 'berjalan', 'berlari', 'bermain', 'bekerja', 'berenang',
        'menangis', 'tertawa', 'tersenyum', 'berteriak', 'menari',
        'bernyanyi', 'menyanyi',
    ];

    private const TRANSITIVE_PREDICATES = [
        'ambil', 'baca', 'bawa', 'beli', 'beri', 'buat', 'bungkus', 'cari',
        'cuci', 'dengar', 'gambar', 'goreng', 'hapus', 'jahit', 'jual',
        'jawab', 'jemput', 'kirim', 'kunjung', 'lempar', 'lihat', 'lukis',
        'makan', 'masak', 'minta', 'minum', 'panggil', 'pakai', 'pegang',
        'potong', 'pukul', 'sapu', 'sentuh', 'simpan', 'siram', 'tanam',
        'taruh', 'tanya', 'tembak', 'tendang', 'terima', 'tulis', 'tutup',
        'temu', 'antar', 'bantu', 'perbaiki', 'pinjam', 'bayar', 'belanja',
        'membaca', 'menulis', 'melihat', 'mendengar', 'membeli', 'membuat',
        'memasak', 'mencuci', 'mencari', 'memakai', 'meminjam', 'membawa',
        'membantu', 'memperbaiki', 'membuka', 'menutup', 'mengambil',
        'memberi', 'mengirim', 'menerima', 'menyimpan', 'memegang',
        'menyentuh', 'menendang', 'melempar', 'memukul',
    ];

    public function analyze(string $sentence): array
    {
        $tokens = preg_split('/\s+/u', trim($sentence), -1, PREG_SPLIT_NO_EMPTY) ?: [];

        if ($tokens === []) {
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

        $normalized = array_map(fn (string $token): string => $this->normalizeToken($token), $tokens);
        $total = count($normalized);

        $predicateIndex = $this->findPredicateIndex($normalized);
        [$predicateIndexes, $predicateStart] = $this->resolvePredicateRun($normalized, $predicateIndex);

        $subjectIndexes = $this->resolveSubject($normalized, $predicateIndex, $predicateStart);

        $contextGroups = $this->resolveContextGroups(
            $normalized,
            $subjectIndexes,
            $predicateIndexes,
            $subjectIndexes !== []
        );

        // Fallback: kalau subjek belum ketemu, ambil kata ganti pertama yang tersisa.
        if ($subjectIndexes === [] && $predicateIndex !== null) {
            $used = array_merge($predicateIndexes, ...array_map(
                fn (array $group): array => $group['indexes'],
                $contextGroups
            ));
            foreach ($normalized as $index => $word) {
                if (! in_array($index, $used, true) && $this->isPronoun($word)) {
                    $subjectIndexes = [$index];
                    break;
                }
            }
        }

        $roleByIndex = [];
        foreach ($subjectIndexes as $index) {
            $roleByIndex[$index] = 'S';
        }
        foreach ($predicateIndexes as $index) {
            $roleByIndex[$index] = 'P';
        }
        foreach ($contextGroups as $group) {
            foreach ($group['indexes'] as $index) {
                $roleByIndex[$index] = 'K';
            }
        }

        // Sisa kata (belum berperan) dianggap objek, kecuali konjungsi/aux
        // yang menempel ke kelompok terdekat.
        $orphans = [];
        for ($index = 0; $index < $total; $index++) {
            if (isset($roleByIndex[$index])) {
                continue;
            }

            $word = $normalized[$index];

            if ($this->isConjunction($word) || $this->isAuxiliary($word)) {
                $orphans[] = $index;
                continue;
            }

            $roleByIndex[$index] = 'O';
        }

        foreach ($orphans as $index) {
            $neighbourRole = $this->findNeighbourRole($roleByIndex, $index, $total);
            if ($neighbourRole !== null) {
                $roleByIndex[$index] = $neighbourRole;
            }
        }

        ksort($roleByIndex);

        // Susun ulang: S - P - O - K (K tempat dulu, lalu waktu).
        $orderedIndexes = $this->orderIndexes($roleByIndex, $contextGroups, $total);

        $correctedTokens = array_map(fn (int $index): string => $tokens[$index], $orderedIndexes);

        $originalFormat = $this->formatRoles($roleByIndex, array_keys($tokens));
        $correctedFormat = $this->formatRoles($roleByIndex, $orderedIndexes);

        $isStandard = $orderedIndexes === array_keys($tokens);
        $statusBaku = $isStandard && $predicateIndex !== null;

        $missing = $this->findMissing($normalized, $roleByIndex, $predicateIndex);

        $tags = $this->buildTags($tokens, $roleByIndex, $contextGroups);

        if ($predicateIndex === null) {
            $message = 'Predikat belum terdeteksi.';
        } elseif ($isStandard && $missing === []) {
            $message = 'Susunan kata sudah sesuai SPOK.';
        } elseif ($isStandard) {
            $message = 'Urutan sudah benar, tetapi ada unsur yang belum lengkap.';
        } else {
            $message = 'Urutan kata disesuaikan ke pola S-P-O-K.';
        }

        return [
            'original' => $sentence,
            'corrected' => implode(' ', $correctedTokens),
            'detectedFormat' => $originalFormat,
            'pattern' => $correctedFormat,
            'statusBaku' => $statusBaku,
            'message' => $message,
            'unsurHilang' => $this->buildUnsurHilang($statusBaku, $missing),
            'missing' => $missing,
            'tags' => $tags,
            'words' => $correctedTokens,
        ];
    }

    private function normalizeToken(string $token): string
    {
        $clean = preg_replace('/^[\p{P}\p{S}]+|[\p{P}\p{S}]+$/u', '', $token) ?? $token;

        return mb_strtolower($clean);
    }

    private function findPredicateIndex(array $tokens): ?int
    {
        foreach ($tokens as $index => $word) {
            if ($this->isPredicate($word)) {
                return $index;
            }
        }

        return null;
    }

    /**
     * Tentukan rentang predikat (termasuk kata bantu di depannya dan
     * kata kerja berurutan setelahnya).
     *
     * @return array{0: array<int>, 1: ?int}
     */
    private function resolvePredicateRun(array $tokens, ?int $predicateIndex): array
    {
        if ($predicateIndex === null) {
            return [[], null];
        }

        $start = $predicateIndex;
        while ($start > 0 && $this->isAuxiliary($tokens[$start - 1])) {
            $start--;
        }

        $end = $predicateIndex;
        $limit = count($tokens) - 1;
        while ($end < $limit) {
            $next = $tokens[$end + 1];
            if ($this->isPredicate($next) && ! $this->isTimeWord($next) && ! $this->isPlaceWord($next)) {
                $end++;
                continue;
            }
            break;
        }

        return [range($start, $end), $start];
    }

    /**
     * @return array<int>
     */
    private function resolveSubject(array $tokens, ?int $predicateIndex, ?int $predicateStart): array
    {
        if ($predicateIndex === null) {
            // Tidak ada predikat: ambil frasa di awal sebagai subjek.
            $indexes = [];
            foreach ($tokens as $index => $word) {
                if ($this->isAuxiliary($word) || $this->isPreposition($word) || $this->isTimeWord($word)) {
                    break;
                }
                $indexes[] = $index;
                if (count($indexes) >= 3) {
                    break;
                }
            }

            return $indexes;
        }

        $limit = $predicateStart ?? $predicateIndex;
        $isState = $this->isStatePredicate($tokens[$predicateIndex]);

        // Lewati keterangan yang berada di awal kalimat
        // (mis. "kemarin saya pergi", "di rumah saya makan", "pasar ibu pergi").
        $start = 0;
        while ($start < $limit) {
            $word = $tokens[$start];

            if ($this->isAuxiliary($word) || $this->isConjunction($word)) {
                $start++;
                continue;
            }

            if ($this->isTimeWord($word)) {
                $start++;
                while ($start < $limit && $this->isTimeWord($tokens[$start])) {
                    $start++;
                }
                continue;
            }

            if ($this->isPreposition($word)) {
                $start++;
                while ($start < $limit
                    && ! $this->isPreposition($tokens[$start])
                    && ! $this->isTimeWord($tokens[$start])
                    && ! $this->isPredicate($tokens[$start])) {
                    $start++;
                }
                continue;
            }

            if (! $isState && $this->isPlaceWord($word)) {
                $start++;
                continue;
            }

            break;
        }

        if ($start >= $limit) {
            // "sakit perut saya" -> subjeknya "perut saya".
            if ($predicateIndex === 0 && $this->isStatePredicate($tokens[0])) {
                $count = count($tokens);
                for ($index = 1; $index < $count - 1; $index++) {
                    if (! $this->isPredicate($tokens[$index])
                        && ($this->isPronoun($tokens[$index + 1])
                            || in_array($tokens[$index + 1], self::POSSESSIVES, true))) {
                        return [$index, $index + 1];
                    }
                }
            }

            return [];
        }

        // Kepala subjek, lalu hanya boleh diikuti penentu/posesif/kata ganti
        // (mis. "anak itu", "ibu saya"). Kata lain setelahnya adalah objek.
        $indexes = [$start];
        for ($index = $start + 1; $index < $limit; $index++) {
            $word = $tokens[$index];

            if ($this->isDeterminer($word)
                || in_array($word, self::POSSESSIVES, true)
                || $this->isPronoun($word)) {
                $indexes[] = $index;
                continue;
            }

            break;
        }

        return $indexes;
    }

    /**
     * @param  array<int>  $subjectIndexes
     * @param  array<int>  $predicateIndexes
     * @return array<int, array{type: string, indexes: array<int>}>
     */
    private function resolveContextGroups(array $tokens, array $subjectIndexes, array $predicateIndexes, bool $subjectFound): array
    {
        $used = array_merge($subjectIndexes, $predicateIndexes);
        $groups = [];
        $total = count($tokens);
        $index = 0;

        while ($index < $total) {
            if (in_array($index, $used, true)) {
                $index++;
                continue;
            }

            $word = $tokens[$index];

            if ($this->isPreposition($word)) {
                $indexes = [$index];
                $next = $index + 1;
                while ($next < $total
                    && ! in_array($next, $used, true)
                    && ! $this->isPreposition($tokens[$next])
                    && ! $this->isConjunction($tokens[$next])
                    && ! $this->isPredicate($tokens[$next])
                    && ($subjectFound || ! $this->isPronoun($tokens[$next]))) {
                    $indexes[] = $next;
                    $next++;
                }

                $groups[] = ['type' => $this->contextType($tokens, $indexes), 'indexes' => $indexes];
                $index = $next;
                continue;
            }

            if ($this->isTimeWord($word)) {
                $indexes = [$index];
                $next = $index + 1;
                while ($next < $total
                    && ! in_array($next, $used, true)
                    && $this->isTimeWord($tokens[$next])
                    && ! $this->isPreposition($tokens[$next])) {
                    $indexes[] = $next;
                    $next++;
                }

                $groups[] = ['type' => 'waktu', 'indexes' => $indexes];
                $index = $next;
                continue;
            }

            if ($this->isPlaceWord($word)) {
                // Kata tempat tanpa preposisi hanya dianggap keterangan bila
                // berada sebelum predikat (pola isyarat S-K-P) atau bila
                // predikatnya kata kerja tak berobjek (mis. "pergi sekolah").
                // Selain itu biarkan menjadi objek (mis. "membeli rumah").
                $predicateStart = $predicateIndexes === [] ? PHP_INT_MAX : min($predicateIndexes);
                $predicateWord = $predicateIndexes === [] ? null : $tokens[min($predicateIndexes)];
                $isContext = $index < $predicateStart
                    || $predicateWord === null
                    || $this->isIntransitive($predicateWord);

                if (! $isContext) {
                    $index++;
                    continue;
                }

                $indexes = [$index];
                $next = $index + 1;
                while ($next < $total
                    && ! in_array($next, $used, true)
                    && $this->isPlaceWord($tokens[$next])
                    && ! $this->isPreposition($tokens[$next])
                    && ! $this->isPredicate($tokens[$next])) {
                    $indexes[] = $next;
                    $next++;
                }

                $groups[] = ['type' => 'tempat', 'indexes' => $indexes];
                $index = $next;
                continue;
            }

            $index++;
        }

        return $groups;
    }

    private function contextType(array $tokens, array $indexes): string
    {
        $words = array_map(fn (int $index): string => $tokens[$index], $indexes);

        if (array_intersect($words, ['di', 'ke', 'dari', 'pada', 'menuju', 'melalui', 'dekat', 'sekitar', 'dalam', 'atas', 'bawah', 'depan', 'belakang', 'samping', 'antara']) !== []) {
            return 'tempat';
        }

        if (array_intersect($words, ['untuk', 'bagi', 'dengan', 'tanpa', 'seperti', 'tentang', 'terhadap', 'kepada', 'oleh']) !== []) {
            return 'cara';
        }

        return 'lain';
    }

    /**
     * @param  array<int, string>  $roleByIndex
     * @param  array<int, array{type: string, indexes: array<int>}>  $contextGroups
     * @return array<int>
     */
    private function orderIndexes(array $roleByIndex, array $contextGroups, int $total): array
    {
        $ordered = [];

        foreach (['S', 'P', 'O'] as $role) {
            for ($index = 0; $index < $total; $index++) {
                if (($roleByIndex[$index] ?? null) === $role) {
                    $ordered[] = $index;
                }
            }
        }

        $priority = ['tempat' => 0, 'cara' => 1, 'lain' => 2, 'waktu' => 3];
        $contextGroups = array_values($contextGroups);
        usort($contextGroups, function (array $a, array $b) use ($priority): int {
            return ($priority[$a['type']] ?? 9) <=> ($priority[$b['type']] ?? 9);
        });

        foreach ($contextGroups as $group) {
            foreach ($group['indexes'] as $index) {
                $ordered[] = $index;
            }
        }

        // Jaga-jaga bila ada indeks yang belum masuk.
        for ($index = 0; $index < $total; $index++) {
            if (! in_array($index, $ordered, true)) {
                $ordered[] = $index;
            }
        }

        return $ordered;
    }

    /**
     * @param  array<int, string>  $roleByIndex
     * @param  array<int>  $indexes
     */
    private function formatRoles(array $roleByIndex, array $indexes): string
    {
        $pattern = [];
        foreach ($indexes as $index) {
            $role = $roleByIndex[$index] ?? null;
            if ($role !== null && end($pattern) !== $role) {
                $pattern[] = $role;
            }
        }

        return $pattern === [] ? '-' : implode('-', $pattern);
    }

    /**
     * @param  array<string>  $tokens
     * @param  array<int, string>  $roleByIndex
     * @return array<int, string>
     */
    private function findMissing(array $tokens, array $roleByIndex, ?int $predicateIndex): array
    {
        $missing = [];

        if (! in_array('S', $roleByIndex, true)) {
            $missing[] = 'Subjek';
        }

        if ($predicateIndex === null) {
            $missing[] = 'Predikat';
        }

        if ($predicateIndex !== null
            && ! in_array('O', $roleByIndex, true)
            && $this->isTransitive($tokens[$predicateIndex])) {
            $missing[] = 'Objek';
        }

        return $missing;
    }

    /**
     * @param  array<string>  $tokens
     * @param  array<int, string>  $roleByIndex
     * @param  array<int, array{type: string, indexes: array<int>}>  $contextGroups
     * @return array<int, array{role: string, label: string}>
     */
    private function buildTags(array $tokens, array $roleByIndex, array $contextGroups): array
    {
        $tags = [];

        foreach (['S', 'P', 'O'] as $role) {
            $words = [];
            foreach ($roleByIndex as $index => $value) {
                if ($value === $role) {
                    $words[] = $tokens[$index];
                }
            }
            if ($words !== []) {
                $tags[] = ['role' => $role, 'label' => $role.': '.implode(' ', $words)];
            }
        }

        $priority = ['tempat' => 0, 'cara' => 1, 'lain' => 2, 'waktu' => 3];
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
     * @param  array<int, string>  $roleByIndex
     */
    private function findNeighbourRole(array $roleByIndex, int $index, int $total): ?string
    {
        for ($next = $index + 1; $next < $total; $next++) {
            if (isset($roleByIndex[$next])) {
                return $roleByIndex[$next];
            }
        }

        for ($previous = $index - 1; $previous >= 0; $previous--) {
            if (isset($roleByIndex[$previous])) {
                return $roleByIndex[$previous];
            }
        }

        return null;
    }

    private function isPredicate(string $word): bool
    {
        if (in_array($word, self::STATE_PREDICATES, true)) {
            return true;
        }

        if (in_array($word, self::PREDICATE_ROOTS, true)) {
            return true;
        }

        foreach ($this->rootCandidates($word) as $candidate) {
            if (in_array($candidate, self::PREDICATE_ROOTS, true)) {
                return true;
            }
        }

        return false;
    }

    private function isStatePredicate(string $word): bool
    {
        return in_array($word, self::STATE_PREDICATES, true);
    }

    private function isTransitive(string $word): bool
    {
        if (in_array($word, self::TRANSITIVE_PREDICATES, true)) {
            return true;
        }

        foreach ($this->rootCandidates($word) as $candidate) {
            if (in_array($candidate, self::TRANSITIVE_PREDICATES, true)) {
                return true;
            }
        }

        return false;
    }

    private function isIntransitive(string $word): bool
    {
        if (in_array($word, self::INTRANSITIVE_PREDICATES, true)) {
            return true;
        }

        foreach ($this->rootCandidates($word) as $candidate) {
            if (in_array($candidate, self::INTRANSITIVE_PREDICATES, true)) {
                return true;
            }
        }

        return false;
    }

    /**
     * @return array<int, string>
     */
    private function rootCandidates(string $word): array
    {
        $candidates = [];
        $prefixes = ['menge', 'meng', 'meny', 'mem', 'men', 'me', 'ber', 'be', 'ter', 'di', 'pem', 'pen', 'per', 'pe'];

        foreach ($prefixes as $prefix) {
            if (! str_starts_with($word, $prefix) || mb_strlen($word) <= mb_strlen($prefix) + 1) {
                continue;
            }

            $rest = mb_substr($word, mb_strlen($prefix));
            $bases = [$rest];

            foreach (['kan', 'an', 'i', 'nya', 'lah'] as $suffix) {
                if (str_ends_with($rest, $suffix) && mb_strlen($rest) > mb_strlen($suffix) + 1) {
                    $bases[] = mb_substr($rest, 0, mb_strlen($rest) - mb_strlen($suffix));
                }
            }

            foreach ($bases as $base) {
                $candidates[] = $base;
            }

            if (in_array($prefix, ['mem', 'men', 'meng', 'meny', 'menge'], true)) {
                foreach ($bases as $base) {
                    if ($this->startsWithVowel($base)) {
                        foreach (['p', 't', 'k', 's', 'm', 'n'] as $sound) {
                            $candidates[] = $sound.$base;
                        }
                        $candidates[] = 'ny'.$base;
                    }
                }
            }
        }

        return array_values(array_unique($candidates));
    }

    private function startsWithVowel(string $word): bool
    {
        return in_array(mb_substr($word, 0, 1), ['a', 'i', 'u', 'e', 'o'], true);
    }

    private function isPronoun(string $word): bool
    {
        return in_array($word, self::PRONOUNS, true);
    }

    private function isDeterminer(string $word): bool
    {
        return in_array($word, self::DETERMINERS, true);
    }

    private function isAuxiliary(string $word): bool
    {
        return in_array($word, self::AUXILIARIES, true);
    }

    private function isConjunction(string $word): bool
    {
        return in_array($word, self::CONJUNCTIONS, true);
    }

    private function isPreposition(string $word): bool
    {
        return in_array($word, self::PREPOSITIONS, true);
    }

    private function isTimeWord(string $word): bool
    {
        return in_array($word, self::TIME_WORDS, true);
    }

    private function isPlaceWord(string $word): bool
    {
        return in_array($word, self::PLACE_WORDS, true);
    }
}
