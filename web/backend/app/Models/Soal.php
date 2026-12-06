<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Soal extends Model
{
    use HasFactory;

    protected $table = 'soal';
    protected $primaryKey = 'id_soal';

    protected $fillable = [
        'id_kuis',
        'instruksi',
        'media_url',
        'kalimat_benar',
        'urutan_soal',
    ];

    // Relasi ke Kuis
    public function kuis()
    {
        return $this->belongsTo(Kuis::class, 'id_kuis', 'id_kuis');
    }

    // Relasi ke Kata Soal (bank kata untuk menyusun kalimat)
    public function kataSoal()
    {
        return $this->hasMany(KataSoal::class, 'id_soal', 'id_soal');
    }
}
