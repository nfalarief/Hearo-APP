<?php

use App\Services\SpokAiRefiner;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('spok:test {kalimat : Kalimat yang akan dianalisis}', function (SpokAiRefiner $refiner) {
    $result = $refiner->analyze($this->argument('kalimat'));

    $this->line('Sumber analisis : '.$result['source']);
    $this->line('Model Gemini    : '.(config('services.gemini.key') ? config('services.gemini.model') : '(API key belum diisi)'));
    $this->newLine();
    $this->table(
        ['Kalimat awal', 'Hasil', 'Pola', 'Status'],
        [[
            $result['original'],
            $result['corrected'],
            $result['pattern'],
            $result['statusBaku'] ? 'Baku' : 'Disesuaikan',
        ]]
    );
})->purpose('Uji koneksi Gemini sekaligus analisis SPOK satu kalimat');
