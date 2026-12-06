<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

// === POLYFILL DARURAT: untuk server tanpa extension mbstring ===
if (!function_exists('mb_split')) {
    function mb_split($pattern, $string, $limit = -1) {
        $result = preg_split('/'.str_replace('/', '\/', $pattern).'/', (string) $string, $limit);
        return $result === false ? [] : $result;
    }
}
if (!function_exists('mb_strimwidth')) {
    function mb_strimwidth($string, $start, $width, $trim_marker = '', $encoding = null) {
        $enc = $encoding ?: 'UTF-8';
        $str = mb_substr((string) $string, (int) $start, null, $enc);
        $avail = (int) $width - mb_strwidth($trim_marker, $enc);
        if (mb_strwidth($str, $enc) <= (int) $width) {
            return $str;
        }
        $out = ''; $w = 0; $len = mb_strlen($str, $enc);
        for ($i = 0; $i < $len; $i++) {
            $ch = mb_substr($str, $i, 1, $enc);
            $cw = mb_strwidth($ch, $enc);
            if ($w + $cw > $avail) break;
            $out .= $ch; $w += $cw;
        }
        return $out.$trim_marker;
    }
}
// === END POLYFILL ===

// === Tentukan API_PREFIX ===
// Prioritas: environment container (Docker env_file) -> file .env -> default "api".
$apiPrefix = '';
$__envPrefix = getenv('API_PREFIX');
if ($__envPrefix === false) {
    $__envPrefix = $_ENV['API_PREFIX'] ?? $_SERVER['API_PREFIX'] ?? '';
}
if (is_string($__envPrefix) && trim($__envPrefix) !== '') {
    $apiPrefix = trim($__envPrefix, " \t\n\r\0\x0B\"'");
} else {
    $apiPrefix = 'api';
    $envPath = __DIR__.'/../.env';
    if (is_readable($envPath)) {
        foreach (file($envPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $__line) {
            $__line = trim($__line);
            if (str_starts_with($__line, 'API_PREFIX=')) {
                $apiPrefix = trim(substr($__line, 11), " \t\n\r\0\x0B\"'");
                break;
            }
        }
    }
}
// === END ===

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        apiPrefix: $apiPrefix,
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Percayai reverse proxy (Caddy) agar IP klien asli terbaca
        // (penting untuk rate limit login & log).
        $middleware->trustProxies(at: '*');
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        //
    })->create();
