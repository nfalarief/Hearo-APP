<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Kamus extends Model
{
    use HasFactory;

    protected $table = 'kamus'; // Sesuaikan jika tabelnya 'kamuses'
    protected $primaryKey = 'id_kamus';

    protected $fillable = [
        'kata',
        'arti',
        'video_isyarat',
        'kategori_spok',
    ];
}