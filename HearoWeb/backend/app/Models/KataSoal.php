<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class KataSoal extends Model
{
    use HasFactory;

    protected $table = 'kata_soal';
    protected $primaryKey = 'id_kata';

    protected $fillable = [
        'id_soal',
        'kata',
        'urutan_benar',
    ];

    // Relasi ke Soal
    public function soal()
    {
        return $this->belongsTo(Soal::class, 'id_soal', 'id_soal');
    }
}
