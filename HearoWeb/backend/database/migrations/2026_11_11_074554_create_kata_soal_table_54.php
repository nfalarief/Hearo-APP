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
    Schema::create('kata_soal', function (Blueprint $table) {
        $table->id('id_kata'); // Ini otomatis BIGINT UNSIGNED
        
        // 1. Buat kolomnya secara eksplisit dengan tipe data yang sama persis
        $table->unsignedBigInteger('id_soal');
        
        $table->string('kata', 50);
        $table->integer('urutan_benar')->nullable();
        $table->timestamps();

        // 2. Deklarasikan relasi foreign key-nya di bawah
        $table->foreign('id_soal')
              ->references('id_soal')
              ->on('soal')
              ->onDelete('cascade');
    });
}

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('kata_soal');
    }
};
