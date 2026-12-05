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
        Schema::create('siswa', function (Blueprint $table) {
            $table->id('id_siswa');
            
            // Tambahkan baris ini (Nullable karena akun siswa bisa dibuat sebelum orang tuanya daftar)
            $table->foreignId('id_orang_tua')
                ->nullable()
                ->constrained('orang_tua', 'id_orang_tua')
                ->nullOnDelete();

            $table->string('nama', 50);
            $table->string('nisn', 25);
            $table->string('kelas', 20);
            $table->string('no_telepon', 15);
            $table->string('email', 50)->unique();
            $table->string('password', 255);
            $table->enum('role', ['guru', 'siswa', 'orang tua'])->default('siswa');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('siswa');
    }
};
