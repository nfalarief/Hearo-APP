<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class Siswa extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    // 1. Kasih tahu Laravel nama tabel aslinya (TIDAK PAKAI 'S')
    protected $table = 'siswa';

    // 2. Kasih tahu Laravel kalau primary key-nya bukan 'id'
    protected $primaryKey = 'id_siswa'; 

    protected $fillable = [
        'id_orang_tua',
        'nama',
        'nisn',
        'kelas',
        'no_telepon',
        'email',
        'password',
        'role',
    ];

    protected $hidden = [
        'password',
    ];

    // Relasi ke Orang Tua
    public function orangTua()
    {
        return $this->belongsTo(OrangTua::class, 'id_orang_tua', 'id_orang_tua');
    }

    public function kelasBelajar()
    {
        return $this->belongsToMany(Kelas::class, 'kelas_siswa', 'id_siswa', 'id_kelas')
            ->withTimestamps();
    }
}