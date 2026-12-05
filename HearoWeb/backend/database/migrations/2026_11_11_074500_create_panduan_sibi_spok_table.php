<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('panduan_sibi_spok', function (Blueprint $table) {
            $table->id('id_panduan');
            $table->foreignId('id_guru')->constrained('guru', 'id_guru')->onDelete('cascade');
            $table->string('judul', 255);
            $table->text('penjelasan');
            $table->string('contoh_tidak_baku', 255);
            $table->string('contoh_perbaikan', 255);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('panduan_sibi_spok');
    }
};
