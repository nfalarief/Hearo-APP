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
        Schema::create('parent_link_requests', function (Blueprint $table) {
            $table->id('id_link_request');

            $table->foreignId('id_orang_tua')
                ->constrained('orang_tua', 'id_orang_tua')
                ->cascadeOnDelete();

            $table->foreignId('id_siswa')
                ->constrained('siswa', 'id_siswa')
                ->cascadeOnDelete();

            // pending  = menunggu persetujuan guru
            // approved = disetujui guru (anak terhubung)
            // rejected = ditolak guru
            $table->enum('status', ['pending', 'approved', 'rejected'])
                ->default('pending');

            $table->timestamps();

            // 1 orang tua hanya boleh punya 1 request untuk 1 siswa
            $table->unique(['id_orang_tua', 'id_siswa'], 'unique_orang_tua_siswa');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('parent_link_requests');
    }
};
