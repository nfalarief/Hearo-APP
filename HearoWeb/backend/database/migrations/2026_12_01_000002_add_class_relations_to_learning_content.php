<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('siswa', function (Blueprint $table) {
            $table->string('kelas', 20)->nullable()->change();
        });

        Schema::table('materi_pembelajaran', function (Blueprint $table) {
            $table->foreignId('id_kelas')->nullable()->after('id_guru')
                ->constrained('kelas', 'id_kelas')->nullOnDelete();
        });

        Schema::table('kuis', function (Blueprint $table) {
            $table->foreignId('id_kelas')->nullable()->after('id_materi')
                ->constrained('kelas', 'id_kelas')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('kuis', function (Blueprint $table) {
            $table->dropConstrainedForeignId('id_kelas');
        });

        Schema::table('materi_pembelajaran', function (Blueprint $table) {
            $table->dropConstrainedForeignId('id_kelas');
        });

        Schema::table('siswa', function (Blueprint $table) {
            $table->string('kelas', 20)->default('')->change();
        });
    }
};
