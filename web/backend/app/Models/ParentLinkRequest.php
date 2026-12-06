<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ParentLinkRequest extends Model
{
    use HasFactory;

    protected $table = 'parent_link_requests';
    protected $primaryKey = 'id_link_request';

    protected $fillable = [
        'id_orang_tua',
        'id_siswa',
        'status',
    ];

    // Relasi ke Orang Tua
    public function orangTua()
    {
        return $this->belongsTo(OrangTua::class, 'id_orang_tua', 'id_orang_tua');
    }

    // Relasi ke Siswa
    public function siswa()
    {
        return $this->belongsTo(Siswa::class, 'id_siswa', 'id_siswa');
    }
}
