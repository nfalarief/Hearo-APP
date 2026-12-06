<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('kelas', function (Blueprint $table) {
            $table->id('id_kelas');
            $table->foreignId('id_guru_pembuat')->constrained('guru', 'id_guru')->cascadeOnDelete();
            $table->string('nama', 100);
            $table->string('kode_gabung', 12)->unique();
            $table->timestamps();
        });

        Schema::create('kelas_guru', function (Blueprint $table) {
            $table->id();
            $table->foreignId('id_kelas')->constrained('kelas', 'id_kelas')->cascadeOnDelete();
            $table->foreignId('id_guru')->constrained('guru', 'id_guru')->cascadeOnDelete();
            $table->string('peran', 20)->default('guru');
            $table->timestamps();
            $table->unique(['id_kelas', 'id_guru']);
        });

        Schema::create('kelas_siswa', function (Blueprint $table) {
            $table->id();
            $table->foreignId('id_kelas')->constrained('kelas', 'id_kelas')->cascadeOnDelete();
            $table->foreignId('id_siswa')->constrained('siswa', 'id_siswa')->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['id_kelas', 'id_siswa']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kelas_siswa');
        Schema::dropIfExists('kelas_guru');
        Schema::dropIfExists('kelas');
    }
};
