<?php

$defaultOrigins = [
    'http://localhost:5173', // Port bawaan Vite (React)
    'http://localhost:3000', // Port bawaan Create React App
    'http://127.0.0.1:5173',
    'http://127.0.0.1:3000',

    // === PRODUCTION ===
    'https://cogati.web.id',
    'https://www.cogati.web.id',
    'https://tugas.24hours.my.id',
    'https://agali.cogati.com',
];

// Izinkan override lewat env CORS_ALLOWED_ORIGINS (pisahkan dengan koma).
// Contoh: CORS_ALLOWED_ORIGINS=http://1.2.3.4,http://domain.com
$envOrigins = env('CORS_ALLOWED_ORIGINS');
if (is_string($envOrigins) && trim($envOrigins) !== '') {
    $allowedOrigins = array_values(array_filter(array_map('trim', explode(',', $envOrigins))));
} else {
    $allowedOrigins = $defaultOrigins;
}

// APP_URL selalu diizinkan (mis. http://IP_SERVER saat deploy via IP).
$appUrl = rtrim((string) env('APP_URL', ''), '/');
if ($appUrl !== '' && ! in_array($appUrl, $allowedOrigins, true)) {
    $allowedOrigins[] = $appUrl;
}

return [
    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    'allowed_methods' => ['*'], // Izinkan GET, POST, PUT, DELETE

    'allowed_origins' => $allowedOrigins,

    'allowed_origins_patterns' => [],

    'allowed_headers' => ['*'], // Izinkan semua header (termasuk Authorization Bearer)

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => true, // Wajib true agar token dan cookie bisa dikirim
];
