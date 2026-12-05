<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Materi extends Model
{
    use HasFactory;

    // Tabel sesuai migration: materi_pembelajaran
    protected $table = 'materi_pembelajaran';
    protected $primaryKey = 'id_materi';

    protected $fillable = [
        'id_guru',
        'id_kelas',
        'judul',
        'deskripsi',
        'file_path',
        'file_name',
        'file_mime',
    ];

    // Relasi ke Guru (pembuat materi)
    public function guru()
    {
        return $this->belongsTo(Guru::class, 'id_guru', 'id_guru');
    }

    public function kelas()
    {
        return $this->belongsTo(Kelas::class, 'id_kelas', 'id_kelas');
    }
}
