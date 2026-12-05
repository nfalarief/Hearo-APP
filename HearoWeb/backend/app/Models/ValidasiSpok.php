<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ValidasiSpok extends Model
{
    use HasFactory;

    protected $table = 'validasi_spok';
    protected $primaryKey = 'id_valid';

    // Pastikan 'id_siswa' ada di dalam array ini!
    protected $fillable = [
        'id_siswa',          
        'kalimat_input',
        'kalimat_perbaikan',
        'unsur_hilang',
        'status_baku',
        'tanggal',
    ];

    public function siswa()
    {
        return $this->belongsTo(Siswa::class, 'id_siswa', 'id_siswa');
    }
}