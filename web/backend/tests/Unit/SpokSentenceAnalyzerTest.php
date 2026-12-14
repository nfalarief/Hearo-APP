<?php

namespace Tests\Unit;

use App\Services\SpokSentenceAnalyzer;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class SpokSentenceAnalyzerTest extends TestCase
{
    public function test_it_reorders_words_without_adding_or_changing_them(): void
    {
        $analysis = (new SpokSentenceAnalyzer)->analyze('Ibu pasar pergi');

        $this->assertSame('Ibu pergi pasar', $analysis['corrected']);
        $this->assertSame(['Ibu', 'pergi', 'pasar'], $analysis['words']);
        $this->assertSame('S-K-P', $analysis['detectedFormat']);
        $this->assertFalse($analysis['statusBaku']);
    }

    public function test_it_keeps_a_sentence_that_is_already_in_spok_order(): void
    {
        $analysis = (new SpokSentenceAnalyzer)->analyze('Ibu makan nasi di rumah.');

        $this->assertSame('Ibu makan nasi di rumah.', $analysis['corrected']);
        $this->assertTrue($analysis['statusBaku']);
    }

    #[DataProvider('standardSentenceProvider')]
    public function test_it_keeps_standard_sentences_unchanged(string $sentence): void
    {
        $analysis = (new SpokSentenceAnalyzer)->analyze($sentence);

        $this->assertSame($sentence, $analysis['corrected']);
        $this->assertTrue($analysis['statusBaku'], 'Kalimat baku seharusnya tidak dianggap salah.');
        $this->assertSame([], $analysis['missing']);
    }

    /**
     * @return array<string, array{0: string}>
     */
    public static function standardSentenceProvider(): array
    {
        return [
            'subjek predikat objek keterangan' => ['Ibu makan nasi di rumah.'],
            'kata kerja berimbuhan' => ['Saya membaca buku cerita.'],
            'keterangan tempat' => ['Ayah bekerja di kantor.'],
            'keterangan untuk' => ['Kakak menulis surat untuk ibu.'],
            'dua objek' => ['Saya memberi ibu hadiah.'],
            'predikat adjektiva' => ['Rumah saya besar.'],
            'predikat nominal' => ['Dia guru bahasa isyarat.'],
            'predikat frasa preposisional' => ['Buku itu di atas meja.'],
            'keterangan waktu dan tempat' => ['Ibu memasak nasi goreng di dapur kemarin.'],
            'frasa waktu majemuk' => ['Kami bermain sepak bola sore ini.'],
            'keterangan cara' => ['Kami belajar bahasa Indonesia dengan rajin.'],
            'keterangan alat' => ['Ayah pergi ke kantor naik motor.'],
            'kalimat pasif' => ['Buku itu dibaca Siti.'],
            'subjek gabungan' => ['Ani dan Budi bermain bola.'],
            'kata kerja berurutan' => ['Saya mencuci tangan sebelum makan.'],
        ];
    }

    #[DataProvider('signOrderProvider')]
    public function test_it_corrects_common_sign_language_word_order(string $sentence, string $expected, string $pattern): void
    {
        $analysis = (new SpokSentenceAnalyzer)->analyze($sentence);

        $this->assertSame($expected, $analysis['corrected']);
        $this->assertSame($pattern, $analysis['pattern']);
    }

    /**
     * @return array<string, array{0: string, 1: string, 2: string}>
     */
    public static function signOrderProvider(): array
    {
        return [
            'predikat di depan' => ['makan saya nasi', 'Saya makan nasi', 'S-P-O'],
            'objek di depan' => ['nasi ibu masak', 'Ibu masak nasi', 'S-P-O'],
            'objek subjek predikat' => ['bola kakak main di lapangan', 'Kakak main bola di lapangan', 'S-P-O-K'],
            'posesif sebagai subjek' => ['buku saya baca', 'Saya baca buku', 'S-P-O'],
            'objek dan subjek' => ['baju itu saya beli di pasar', 'Saya beli baju itu di pasar', 'S-P-O-K'],
            'kata bantu di depan' => ['sedang saya makan nasi', 'Saya sedang makan nasi', 'S-P-O'],
            'negasi di depan' => ['tidak saya suka sayur', 'Saya tidak suka sayur', 'S-P-O'],
            'adverbia di depan' => ['sangat dia pintar', 'Dia sangat pintar', 'S-P'],
            'predikat adjektiva di depan' => ['sakit perut saya', 'Perut saya sakit', 'S-P'],
            'subjek di belakang adjektiva' => ['besar rumah saya', 'Rumah saya besar', 'S-P'],
            'adjektiva dan subjek' => ['pedas sambal ini', 'Sambal ini pedas', 'S-P'],
            'keterangan waktu di depan' => ['kemarin nasi ibu masak', 'Ibu masak nasi kemarin', 'S-P-O-K'],
            'keterangan jam di depan' => ['pukul lima saya bangun', 'Saya bangun pukul lima', 'S-P-K'],
            'keterangan tempat di depan' => ['di rumah saya makan nasi', 'Saya makan nasi di rumah', 'S-P-O-K'],
            'predikat sebelum subjek' => ['pergi saya sekolah', 'Saya pergi sekolah', 'S-P-K'],
        ];
    }

    public function test_it_detects_nominal_and_prepositional_predicates(): void
    {
        $analyzer = new SpokSentenceAnalyzer;

        $nominal = $analyzer->analyze('Dia guru bahasa isyarat.');
        $this->assertSame('S-P', $nominal['pattern']);
        $this->assertTrue($nominal['statusBaku']);

        $prepositional = $analyzer->analyze('Adik di sekolah.');
        $this->assertSame('S-P', $prepositional['pattern']);
        $this->assertTrue($prepositional['statusBaku']);
    }

    #[DataProvider('questionAndCommandProvider')]
    public function test_it_does_not_reverse_questions_and_commands(string $sentence): void
    {
        $analysis = (new SpokSentenceAnalyzer)->analyze($sentence);

        $this->assertSame($sentence, $analysis['corrected']);
        $this->assertTrue($analysis['statusBaku']);
    }

    /**
     * @return array<string, array{0: string}>
     */
    public static function questionAndCommandProvider(): array
    {
        return [
            'kalimat tanya siapa' => ['Siapa yang makan nasi?'],
            'kalimat tanya di mana' => ['Di mana kamu tinggal?'],
            'kalimat tanya apa' => ['Apa yang kamu makan?'],
            'kalimat tanya kapan' => ['Kapan kamu pergi?'],
            'kalimat perintah tolong' => ['Tolong ambil buku itu.'],
            'kalimat perintah jangan' => ['Jangan lari di kelas.'],
        ];
    }

    public function test_it_preserves_final_punctuation_when_reordering(): void
    {
        $analysis = (new SpokSentenceAnalyzer)->analyze('nasi ibu masak kemarin.');

        $this->assertSame('Ibu masak nasi kemarin.', $analysis['corrected']);
        $this->assertSame('nasi ibu masak kemarin.', $analysis['original']);
    }

    #[DataProvider('wordPreservationProvider')]
    public function test_it_never_adds_or_removes_words(string $sentence): void
    {
        $analysis = (new SpokSentenceAnalyzer)->analyze($sentence);

        $originalWords = preg_split('/\s+/u', trim($sentence)) ?: [];
        $correctedWords = $analysis['words'];

        $normalize = fn (string $word): string => mb_strtolower(
            preg_replace('/^[\p{P}\p{S}]+|[\p{P}\p{S}]+$/u', '', $word) ?? $word
        );

        $originalWords = array_map($normalize, $originalWords);
        $correctedWords = array_map($normalize, $correctedWords);

        sort($originalWords);
        sort($correctedWords);

        $this->assertSame($originalWords, $correctedWords);
    }

    /**
     * @return array<string, array{0: string}>
     */
    public static function wordPreservationProvider(): array
    {
        return [
            'urutan isyarat' => ['ibu pasar pergi'],
            'objek di depan' => ['bola kakak main di lapangan'],
            'kalimat tanya' => ['Apa yang kamu makan?'],
            'kalimat perintah' => ['Jangan lari di kelas.'],
            'kalimat baku' => ['Ibu makan nasi di rumah.'],
        ];
    }
}
