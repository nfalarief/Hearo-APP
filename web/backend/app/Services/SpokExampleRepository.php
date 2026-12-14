<?php

namespace App\Services;

use App\Models\ValidasiSpok;

/**
 * Sumber contoh untuk "RAG" sederhana fitur SPOK.
 *
 * Contoh diambil dari riwayat validasi_spok milik pengguna, lalu diperingkat
 * berdasarkan kemiripan kata dengan kalimat yang sedang dianalisis. Jika
 * riwayat masih kosong (atau database bermasalah), daftar contoh harian
 * bawaan dipakai sebagai cadangan.
 */
class SpokExampleRepository
{
    /**
     * Contoh kalimat harian yang sudah baku / umum dipakai.
     *
     * @var array<int, array{input: string, corrected: string}>
     */
    private const CURATED = [
        ['input' => 'nasi ibu masak', 'corrected' => 'ibu masak nasi'],
        ['input' => 'bola kakak main di lapangan', 'corrected' => 'kakak main bola di lapangan'],
        ['input' => 'buku saya baca', 'corrected' => 'saya baca buku'],
        ['input' => 'kemarin nasi ibu masak', 'corrected' => 'ibu masak nasi kemarin'],
        ['input' => 'di rumah saya makan nasi', 'corrected' => 'saya makan nasi di rumah'],
        ['input' => 'pukul lima saya bangun', 'corrected' => 'saya bangun pukul lima'],
        ['input' => 'pergi saya sekolah', 'corrected' => 'saya pergi sekolah'],
        ['input' => 'sakit perut saya', 'corrected' => 'perut saya sakit'],
        ['input' => 'besar rumah saya', 'corrected' => 'rumah saya besar'],
        ['input' => 'sedang saya makan nasi', 'corrected' => 'saya sedang makan nasi'],
        ['input' => 'tidak saya suka sayur', 'corrected' => 'saya tidak suka sayur'],
        ['input' => 'ibu makan nasi di rumah', 'corrected' => 'ibu makan nasi di rumah'],
        ['input' => 'ayah membeli sayur di pasar pagi ini', 'corrected' => 'ayah membeli sayur di pasar pagi ini'],
        ['input' => 'kami belajar bahasa indonesia dengan rajin', 'corrected' => 'kami belajar bahasa indonesia dengan rajin'],
        ['input' => 'dia guru bahasa isyarat', 'corrected' => 'dia guru bahasa isyarat'],
        ['input' => 'buku itu di atas meja', 'corrected' => 'buku itu di atas meja'],
        ['input' => 'siapa yang makan nasi?', 'corrected' => 'siapa yang makan nasi?'],
        ['input' => 'tolong tutup pintu', 'corrected' => 'tolong tutup pintu'],
    ];

    /**
     * @return array<int, array{input: string, corrected: string}>
     */
    public function examplesFor(string $sentence, int $limit = 8): array
    {
        $limit = max(1, min(20, $limit));
        $inputWords = $this->words($sentence);

        $examples = array_values(array_filter(
            $this->storedExamples(),
            fn (array $example): bool => $this->score($inputWords, $example['input']) > 0
        ));

        usort($examples, function (array $a, array $b) use ($inputWords): int {
            return $this->score($inputWords, $b['input']) <=> $this->score($inputWords, $a['input']);
        });

        $examples = array_slice($examples, 0, $limit);

        if (count($examples) < $limit) {
            $seen = array_map(
                fn (array $example): string => $this->normalize($example['input']),
                $examples
            );

            foreach (self::CURATED as $example) {
                if (count($examples) >= $limit) {
                    break;
                }

                $key = $this->normalize($example['input']);

                if (in_array($key, $seen, true)) {
                    continue;
                }

                $examples[] = $example;
                $seen[] = $key;
            }
        }

        return $examples;
    }

    /**
     * Ambil beberapa riwayat terbaru yang bisa dijadikan contoh.
     *
     * @return array<int, array{input: string, corrected: string}>
     */
    private function storedExamples(): array
    {
        try {
            return ValidasiSpok::query()
                ->whereNotNull('kalimat_input')
                ->whereNotNull('kalimat_perbaikan')
                ->latest('tanggal')
                ->limit(200)
                ->get(['kalimat_input', 'kalimat_perbaikan'])
                ->map(fn (ValidasiSpok $row): array => [
                    'input' => (string) $row->kalimat_input,
                    'corrected' => (string) $row->kalimat_perbaikan,
                ])
                ->all();
        } catch (\Throwable $exception) {
            // Database belum siap / migrasi belum jalan: cukup pakai contoh bawaan.
            return [];
        }
    }

    /**
     * @param  array<int, string>  $inputWords
     */
    private function score(array $inputWords, string $candidate): float
    {
        $candidateWords = $this->words($candidate);

        if ($inputWords === [] || $candidateWords === []) {
            return 0.0;
        }

        $intersection = count(array_intersect($inputWords, $candidateWords));
        $union = count(array_unique(array_merge($inputWords, $candidateWords)));

        return $union === 0 ? 0.0 : $intersection / $union;
    }

    /**
     * @return array<int, string>
     */
    private function words(string $sentence): array
    {
        $clean = preg_replace('/[\p{P}\p{S}]+/u', ' ', mb_strtolower($sentence)) ?? '';

        return array_values(array_unique(array_filter(
            preg_split('/\s+/u', trim($clean), -1, PREG_SPLIT_NO_EMPTY) ?: [],
            fn (string $word): bool => $word !== ''
        )));
    }

    private function normalize(string $sentence): string
    {
        return implode(' ', $this->words($sentence));
    }
}
