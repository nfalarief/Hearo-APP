<?php

namespace Tests\Feature;

use App\Models\Siswa;
use App\Models\ValidasiSpok;
use App\Services\SpokAiRefiner;
use App\Services\SpokSentenceAnalyzer;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class SpokAiRefinerTest extends TestCase
{
    use RefreshDatabase;

    public function test_it_uses_gemini_as_the_primary_analyzer(): void
    {
        $this->configureAi();

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response($this->geminiResponse([
                'corrected' => 'Ibu masak nasi',
                'statusBaku' => false,
                'missing' => [],
                'message' => 'Urutan kata disesuaikan ke pola S-P-O-K.',
                'roles' => [
                    ['word' => 'Ibu', 'role' => 'S'],
                    ['word' => 'masak', 'role' => 'P'],
                    ['word' => 'nasi', 'role' => 'O'],
                ],
            ]), 200),
        ]);

        $analysis = app(SpokAiRefiner::class)->analyze('nasi ibu masak');

        $this->assertSame('ai', $analysis['source']);
        $this->assertSame('Ibu masak nasi', $analysis['corrected']);
        $this->assertSame(['Ibu', 'masak', 'nasi'], $analysis['words']);
        $this->assertSame('S-P-O', $analysis['pattern']);
        $this->assertSame('O-S-P', $analysis['detectedFormat']);
        $this->assertFalse($analysis['statusBaku']);
        $this->assertSame([], $analysis['missing']);
        $this->assertSame(['S', 'P', 'O'], array_column($analysis['tags'], 'role'));

        Http::assertSent(function (Request $request): bool {
            $text = $request->data()['contents'][0]['parts'][0]['text'] ?? '';

            return str_contains($text, '<kalimat>nasi ibu masak</kalimat>')
                && str_contains($text, 'Contoh kalimat nyata');
        });
    }

    public function test_it_falls_back_to_rules_when_ai_adds_or_removes_words(): void
    {
        $this->configureAi();

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response($this->geminiResponse([
                'corrected' => 'Ibu pergi pasar sekarang',
                'statusBaku' => false,
                'missing' => [],
                'message' => 'Urutan kata disesuaikan.',
                'roles' => [
                    ['word' => 'Ibu', 'role' => 'S'],
                    ['word' => 'pergi', 'role' => 'P'],
                    ['word' => 'pasar', 'role' => 'O'],
                    ['word' => 'sekarang', 'role' => 'K'],
                ],
            ]), 200),
        ]);

        $analysis = app(SpokAiRefiner::class)->analyze('ibu pasar pergi');

        $this->assertSame('rule', $analysis['source']);
        $this->assertSame('ibu pergi pasar', $analysis['corrected']);
    }

    public function test_it_falls_back_to_rules_when_gemini_returns_an_error(): void
    {
        $this->configureAi();

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response(['error' => 'quota'], 429),
        ]);

        $analysis = app(SpokAiRefiner::class)->analyze('nasi ibu masak');
        $expected = app(SpokSentenceAnalyzer::class)->analyze('nasi ibu masak');

        $this->assertSame('rule', $analysis['source']);
        $this->assertSame($expected['corrected'], $analysis['corrected']);
        $this->assertSame($expected['pattern'], $analysis['pattern']);
    }

    public function test_it_does_not_call_ai_when_no_api_key_is_configured(): void
    {
        config([
            'services.gemini.key' => '',
            'services.spok_ai.enabled' => true,
        ]);
        Http::fake();

        $analysis = app(SpokAiRefiner::class)->analyze('nasi ibu masak');

        $this->assertSame('rule', $analysis['source']);
        Http::assertNothingSent();
    }

    public function test_it_puts_recent_validation_history_into_the_prompt_as_rag_examples(): void
    {
        $this->configureAi();

        $siswa = Siswa::create([
            'nama' => 'Siswa AI',
            'nisn' => '9999999999',
            'kelas' => '10-A',
            'no_telepon' => '081200000000',
            'email' => 'siswa-ai@example.test',
            'password' => Hash::make('password-aman'),
            'role' => 'siswa',
        ]);

        ValidasiSpok::create([
            'id_siswa' => $siswa->id_siswa,
            'kalimat_input' => 'sepatu adik beli di toko',
            'kalimat_perbaikan' => 'adik beli sepatu di toko',
            'unsur_hilang' => 'Urutan kata disesuaikan ke SPOK',
            'status_baku' => false,
            'tanggal' => now(),
        ]);

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response($this->geminiResponse([
                'corrected' => 'Adik beli sepatu di toko',
                'statusBaku' => false,
                'missing' => [],
                'message' => 'Urutan kata disesuaikan ke pola S-P-O-K.',
                'roles' => [
                    ['word' => 'Adik', 'role' => 'S'],
                    ['word' => 'beli', 'role' => 'P'],
                    ['word' => 'sepatu', 'role' => 'O'],
                    ['word' => 'di', 'role' => 'K'],
                    ['word' => 'toko', 'role' => 'K'],
                ],
            ]), 200),
        ]);

        app(SpokAiRefiner::class)->analyze('sepatu adik beli di toko');

        Http::assertSent(function (Request $request): bool {
            $text = $request->data()['contents'][0]['parts'][0]['text'] ?? '';

            return str_contains($text, 'Input: "sepatu adik beli di toko" -> Baku: "adik beli sepatu di toko"');
        });
    }

    public function test_it_caches_ai_results_to_reduce_api_calls(): void
    {
        $this->configureAi();
        config(['services.spok_ai.cache_ttl' => 3600]);

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response($this->geminiResponse([
                'corrected' => 'Ibu masak nasi',
                'statusBaku' => false,
                'missing' => [],
                'message' => 'Urutan kata disesuaikan.',
                'roles' => [
                    ['word' => 'Ibu', 'role' => 'S'],
                    ['word' => 'masak', 'role' => 'P'],
                    ['word' => 'nasi', 'role' => 'O'],
                ],
            ]), 200),
        ]);

        $refiner = app(SpokAiRefiner::class);
        $first = $refiner->analyze('nasi ibu masak');
        $second = $refiner->analyze('nasi ibu masak');

        $this->assertSame('ai', $first['source']);
        $this->assertSame('ai', $second['source']);
        Http::assertSentCount(1);
    }

    private function configureAi(): void
    {
        Cache::flush();

        config([
            'services.gemini.key' => 'test-key',
            'services.gemini.base_url' => 'https://generativelanguage.googleapis.com/v1beta',
            'services.gemini.model' => 'gemini-test',
            'services.gemini.timeout' => 5,
            'services.spok_ai.enabled' => true,
            'services.spok_ai.cache_ttl' => 0,
            'services.spok_ai.rag_limit' => 8,
        ]);
    }

    /**
     * @param  array<string, mixed>  $payload
     * @return array<string, mixed>
     */
    private function geminiResponse(array $payload): array
    {
        return [
            'candidates' => [
                [
                    'content' => [
                        'parts' => [
                            ['text' => json_encode($payload, JSON_UNESCAPED_UNICODE)],
                        ],
                    ],
                ],
            ],
        ];
    }
}
