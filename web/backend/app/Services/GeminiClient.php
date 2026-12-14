<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Klien tipis untuk Google Gemini (generateContent) yang selalu meminta
 * jawaban dalam bentuk JSON.
 */
class GeminiClient
{
    public function isConfigured(): bool
    {
        return trim((string) config('services.gemini.key')) !== '';
    }

    /**
     * Kirim prompt ke Gemini dan kembalikan hasil JSON yang sudah didekode.
     *
     * @param  array<string, mixed>|null  $responseSchema
     * @return array<string, mixed>|null
     */
    public function generateJson(string $prompt, ?array $responseSchema = null): ?array
    {
        if (! $this->isConfigured()) {
            return null;
        }

        $baseUrl = rtrim((string) config('services.gemini.base_url'), '/');
        $model = trim((string) config('services.gemini.model'));
        $timeout = max(5, (int) config('services.gemini.timeout', 20));

        if ($baseUrl === '' || $model === '') {
            return null;
        }

        $generationConfig = [
            'maxOutputTokens' => 1024,
            'responseMimeType' => 'application/json',
        ];

        if ($responseSchema !== null) {
            $generationConfig['responseSchema'] = $responseSchema;
        }

        try {
            $response = Http::timeout($timeout)
                ->acceptJson()
                ->asJson()
                ->post(
                    $baseUrl.'/models/'.$model.':generateContent?key='.urlencode((string) config('services.gemini.key')),
                    [
                        'contents' => [
                            [
                                'role' => 'user',
                                'parts' => [['text' => $prompt]],
                            ],
                        ],
                        'generationConfig' => $generationConfig,
                    ]
                );

            if (! $response->successful()) {
                Log::warning('Permintaan Gemini untuk SPOK gagal.', [
                    'status' => $response->status(),
                    'body' => mb_substr($response->body(), 0, 500),
                ]);

                return null;
            }

            $text = $response->json('candidates.0.content.parts.0.text');

            if (! is_string($text) || trim($text) === '') {
                return null;
            }

            return $this->decodeJson($text);
        } catch (\Throwable $exception) {
            Log::warning('Permintaan Gemini untuk SPOK error.', [
                'message' => $exception->getMessage(),
            ]);

            return null;
        }
    }

    /**
     * @return array<string, mixed>|null
     */
    private function decodeJson(string $text): ?array
    {
        $text = trim($text);

        if (preg_match('/^```(?:json)?\s*(.*?)\s*```$/s', $text, $matches) === 1) {
            $text = $matches[1];
        }

        $decoded = json_decode($text, true);

        return is_array($decoded) ? $decoded : null;
    }
}
