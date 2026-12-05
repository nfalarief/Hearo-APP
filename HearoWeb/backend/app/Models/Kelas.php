<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Kelas extends Model
{
    use HasFactory;

    protected $table = 'kelas';
    protected $primaryKey = 'id_kelas';

    protected $fillable = [
        'id_guru_pembuat',
        'nama',
        'kode_gabung',
    ];

    public function guru()
    {
        return $this->belongsToMany(Guru::class, 'kelas_guru', 'id_kelas', 'id_guru')
            ->withPivot('peran')
            ->withTimestamps();
    }

    public function siswa()
    {
        return $this->belongsToMany(Siswa::class, 'kelas_siswa', 'id_kelas', 'id_siswa')
            ->withTimestamps();
    }

    public function materi()
    {
        return $this->hasMany(Materi::class, 'id_kelas', 'id_kelas');
    }
}
