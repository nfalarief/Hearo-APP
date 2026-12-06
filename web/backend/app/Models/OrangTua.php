<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable; // Pakai Authenticatable agar bisa login/bikin token
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class OrangTua extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $table = 'orang_tua';
    protected $primaryKey = 'id_orang_tua'; 

    protected $fillable = [
        'nama',
        'no_telepon',
        'email',
        'password',
        'role',
    ];

    protected $hidden = [
        'password',
    ];

    // Relasi ke Siswa (1:N) - Satu orang tua bisa punya lebih dari 1 anak/siswa
    public function siswa()
    {
        return $this->hasMany(Siswa::class, 'id_orang_tua', 'id_orang_tua');
    }
}