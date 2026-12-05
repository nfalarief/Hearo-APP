<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class Guru extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $table = 'guru';
    protected $primaryKey = 'id_guru';

    protected $fillable = [
        'nama',
        'nip',
        'no_telepon',
        'email',
        'password',
        'role',
    ];

    protected $hidden = [
        'password',
    ];

    public function kelasMengajar()
    {
        return $this->belongsToMany(Kelas::class, 'kelas_guru', 'id_guru', 'id_kelas')
            ->withPivot('peran')
            ->withTimestamps();
    }
}
