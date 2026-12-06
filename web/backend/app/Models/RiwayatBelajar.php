<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RiwayatBelajar extends Model
{
    use HasFactory;

    protected $table = 'riwayat_belajar';
    protected $primaryKey = 'id_riwayat';

    protected $fillable = [
        'id_siswa',
        'id_kuis',
        'skor',
        'tanggal_pengerjaan',
    ];

    protected $casts = [
        'tanggal_pengerjaan' => 'datetime',
    ];

    // Relasi ke Siswa
    public function siswa()
    {
        return $this->belongsTo(Siswa::class, 'id_siswa', 'id_siswa');
    }

    // Relasi ke Kuis (beserta skor lulus & materi-nya)
    public function kuis()
    {
        return $this->belongsTo(Kuis::class, 'id_kuis', 'id_kuis');
    }
}
