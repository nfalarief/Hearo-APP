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
        Schema::create('guru', function (Blueprint $table) {
            $table->id('id_guru');
            $table->string('nama', 50);
            $table->string('nip', 25)->unique();
            $table->string('no_telepon', 15);
            $table->string('email', 50)->unique();
            $table->string('password', 255); // Catatan: Ubah ke 255 untuk menampung Hash Laravel
            $table->enum('role', ['guru', 'siswa', 'orang tua'])->default('guru');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('guru');
    }
};
