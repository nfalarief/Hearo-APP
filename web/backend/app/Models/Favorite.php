<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Favorite extends Model
{
    use HasFactory;

    // Sesuaikan dengan nama tabel di database (biasanya 'favorites' atau 'favorit')
    protected $table = 'favorites'; 
    protected $primaryKey = 'id_favorite'; // Sesuaikan jika primary key beda

    protected $fillable = [
        'id_siswa',
        'id_kamus', // Atau kolom referensi materi/kata yang disimpan
    ];

    public function siswa()
    {
        return $this->belongsTo(Siswa::class, 'id_siswa', 'id_siswa');
    }
}