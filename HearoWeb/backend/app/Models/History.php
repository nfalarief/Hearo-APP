<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class History extends Model
{
    use HasFactory;

    // Ubah jadi 'histories' jika nama tabel di database pakai 'es'
    protected $table = 'histories'; 
    protected $primaryKey = 'id_history';

    protected $fillable = [
        'id_siswa',
        'aktivitas',
        'keterangan',
        'tanggal',
    ];

    public function siswa()
    {
        return $this->belongsTo(Siswa::class, 'id_siswa', 'id_siswa');
    }
}