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
        Schema::create('soal', function (Blueprint $table) {
            $table->id('id_soal'); // Primary key
            
            $table->unsignedBigInteger('id_kuis'); // Foreign key ke tabel kuis
            
            $table->string('instruksi', 255);
            $table->string('media_url', 255)->nullable();
            $table->string('kalimat_benar', 255);
            $table->integer('urutan_soal');
            $table->timestamps();

            // Deklarasi relasi
            $table->foreign('id_kuis')
                ->references('id_kuis')
                ->on('kuis')
                ->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('soal');
    }
};
