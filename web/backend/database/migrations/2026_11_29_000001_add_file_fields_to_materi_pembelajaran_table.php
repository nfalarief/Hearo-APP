<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('materi_pembelajaran', function (Blueprint $table) {
            $table->string('file_path')->nullable();
            $table->string('file_name')->nullable();
            $table->string('file_mime', 150)->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('materi_pembelajaran', function (Blueprint $table) {
            $table->dropColumn(['file_path', 'file_name', 'file_mime']);
        });
    }
};
