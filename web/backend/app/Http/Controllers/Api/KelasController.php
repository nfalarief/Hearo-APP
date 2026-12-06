<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Guru;
use App\Models\Kelas;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Validator;

class KelasController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        if ($user instanceof Guru) {
            $kelas = Kelas::with([
                'guru:guru.id_guru,nama,email',
                'siswa:siswa.id_siswa,nama,nisn,email',
            ])->whereHas('guru', fn ($query) => $query->where('guru.id_guru', $user->id_guru))
                ->orderBy('nama')
                ->get();
        } elseif ($user instanceof Siswa) {
            $kelas = $user->kelasBelajar()
                ->with(['guru:guru.id_guru,nama,email'])
                ->withCount('siswa')
                ->orderBy('nama')
                ->get()
                ->makeHidden('pivot');
        } else {
            return response()->json(['message' => 'Hanya akun guru atau siswa yang dapat mengakses kelas.'], 403);
        }

        return response()->json(['message' => 'Daftar kelas berhasil diambil', 'data' => $kelas], 200);
    }

    public function store(Request $request)
    {
        $guru = $request->user();
        if (! $guru instanceof Guru) {
            return response()->json(['message' => 'Hanya akun guru yang dapat membuat kelas.'], 403);
        }

        $validator = Validator::make($request->all(), [
            'nama' => 'required|string|max:100',
        ]);
        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $kelas = DB::transaction(function () use ($request, $guru) {
            do {
                $kode = Str::upper(Str::random(8));
            } while (Kelas::where('kode_gabung', $kode)->exists());

            $kelas = Kelas::create([
                'id_guru_pembuat' => $guru->id_guru,
                'nama' => trim($request->nama),
                'kode_gabung' => $kode,
            ]);
            $kelas->guru()->attach($guru->id_guru, ['peran' => 'pemilik']);

            return $kelas;
        });

        return response()->json([
            'message' => 'Kelas berhasil dibuat',
            'data' => $kelas->load(['guru:guru.id_guru,nama,email', 'siswa:siswa.id_siswa,nama,nisn,email']),
        ], 201);
    }

    public function join(Request $request)
    {
        $siswa = $request->user();
        if (! $siswa instanceof Siswa) {
            return response()->json(['message' => 'Hanya akun siswa yang dapat bergabung melalui kode kelas.'], 403);
        }

        $validator = Validator::make($request->all(), [
            'kode_gabung' => 'required|string|max:12',
        ]);
        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $kelas = Kelas::where('kode_gabung', Str::upper(trim($request->kode_gabung)))->first();
        if (! $kelas) {
            return response()->json(['message' => 'Kode kelas tidak ditemukan.'], 404);
        }

        if ($siswa->kelasBelajar()->where('kelas.id_kelas', $kelas->id_kelas)->exists()) {
            return response()->json(['message' => 'Anda sudah bergabung dengan kelas ini.'], 409);
        }

        $siswa->kelasBelajar()->attach($kelas->id_kelas);

        return response()->json([
            'message' => 'Berhasil bergabung ke kelas',
            'data' => $kelas->load('guru:guru.id_guru,nama,email')->loadCount('siswa'),
        ], 200);
    }

    public function addTeacher(Request $request, $id)
    {
        $guru = $request->user();
        if (! $guru instanceof Guru) {
            return response()->json(['message' => 'Hanya akun guru yang dapat menambahkan guru.'], 403);
        }

        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
        ]);
        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $kelas = Kelas::with('guru')->find($id);
        if (! $kelas) {
            return response()->json(['message' => 'Kelas tidak ditemukan.'], 404);
        }
        if (! $kelas->guru->contains('id_guru', $guru->id_guru)) {
            return response()->json(['message' => 'Anda bukan pengajar di kelas ini.'], 403);
        }

        $guruTambahan = Guru::where('email', $request->email)->first();
        if (! $guruTambahan) {
            return response()->json(['message' => 'Akun guru dengan email tersebut tidak ditemukan.'], 404);
        }
        if ($kelas->guru->contains('id_guru', $guruTambahan->id_guru)) {
            return response()->json(['message' => 'Guru tersebut sudah bergabung di kelas ini.'], 409);
        }

        $kelas->guru()->attach($guruTambahan->id_guru, ['peran' => 'guru']);

        return response()->json([
            'message' => 'Guru berhasil ditambahkan ke kelas',
            'data' => $kelas->load(['guru:guru.id_guru,nama,email', 'siswa:siswa.id_siswa,nama,nisn,email']),
        ], 200);
    }
}
