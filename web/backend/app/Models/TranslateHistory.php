<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TranslateHistory extends Model
{
    use HasFactory;

    protected $table = 'translate_histories'; // Sesuaikan dengan nama tabel di database jika ada
    protected $primaryKey = 'id_translate';

    protected $fillable = [
        'id_siswa',
        'teks_input',
        'hasil_translate',
    ];
}