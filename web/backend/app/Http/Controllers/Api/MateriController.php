<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Guru;
use App\Models\Materi;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

class MateriController extends Controller
{
    /**
     * Ekstensi & MIME yang diizinkan untuk materi.
     *
     * Catatan: validasi memakai "extensions" (bukan "mimes") karena file PPTX
     * sering terdeteksi sebagai application/zip oleh fileinfo, sehingga
     * validasi "mimes" menolak file yang sebenarnya valid.
     */
    private const ALLOWED_EXTENSIONS = ['jpg', 'jpeg', 'png', 'pdf', 'ppt', 'pptx'];

    private const MIME_BY_EXTENSION = [
        'jpg' => 'image/jpeg',
        'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'pdf' => 'application/pdf',
        'ppt' => 'application/vnd.ms-powerpoint',
        'pptx' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    ];

    private const VALIDATION_MESSAGES = [
        'judul.required' => 'Judul materi wajib diisi.',
        'judul.string' => 'Judul materi tidak valid.',
        'judul.max' => 'Judul materi maksimal 100 karakter.',
        'id_kelas.required' => 'Pilih kelas untuk materi ini.',
        'id_kelas.integer' => 'Kelas yang dipilih tidak valid.',
        'id_kelas.exists' => 'Kelas yang dipilih tidak ditemukan.',
        'file.required' => 'Pilih file materi sebelum menerbitkan.',
        'file.file' => 'File materi tidak valid atau gagal diunggah.',
        'file.max' => 'Ukuran file maksimal 2 MB.',
        'file.extensions' => 'Format file harus JPG, PNG, PDF, PPT, atau PPTX.',
    ];

    /**
     * Aturan validasi file materi.
     */
    private function fileRules(bool $required): array
    {
        return [
            $required ? 'required' : 'nullable',
            'file',
            'max:2048', // 2 MB dalam kilobyte (mengikuti upload_max_filesize cPanel)
            'extensions:'.implode(',', self::ALLOWED_EXTENSIONS),
        ];
    }

    /**
     * Tentukan MIME dari ekstensi file (server-side, bukan tebakan klien).
     */
    private function resolveMime(UploadedFile $file): string
    {
        $extension = strtolower($file->getClientOriginalExtension());

        return self::MIME_BY_EXTENSION[$extension] ?? 'application/octet-stream';
    }

    /**
     * Folder penyimpanan file materi (setara root disk "local").
     */
    private function materiDirectory(): string
    {
        return storage_path('app/private/materi');
    }

    /**
     * Simpan file upload tanpa Storage/Flysystem.
     *
     * Penting: facade Storage::disk('local') membuat Flysystem LocalFilesystemAdapter,
     * yang selalu meng-instansiasi finfo. Di server tanpa ekstensi "fileinfo"
     * hal itu melempar "Class finfo not found". Dengan $file->move() + nama file
     * manual, proses simpan tidak butuh deteksi MIME sama sekali.
     *
     * @return string|null Path relatif (contoh: "materi/xxxx.pdf")
     */
    private function storeMateriFile(UploadedFile $file): ?string
    {
        $directory = $this->materiDirectory();

        if (! is_dir($directory) && ! @mkdir($directory, 0755, true) && ! is_dir($directory)) {
            return null;
        }

        $extension = strtolower($file->getClientOriginalExtension());
        $name = Str::random(40).($extension !== '' ? '.'.$extension : '');

        try {
            $file->move($directory, $name);
        } catch (\Throwable $exception) {
            report($exception);

            return null;
        }

        return 'materi/'.$name;
    }

    /**
     * Hapus file materi berdasarkan path relatif.
     */
    private function deleteMateriFile(?string $relativePath): void
    {
        $path = $this->materiAbsolutePath($relativePath);
        if ($path !== null) {
            @unlink($path);
        }
    }

    /**
     * Ubah path relatif menjadi path absolut, atau null jika file tidak ada.
     */
    private function materiAbsolutePath(?string $relativePath): ?string
    {
        if (! $relativePath) {
            return null;
        }

        $path = storage_path('app/private/'.ltrim($relativePath, '/'));

        return is_file($path) ? $path : null;
    }

    // Menampilkan semua daftar materi
    public function index(Request $request)
    {
        $user = $request->user();
        if ($user instanceof Guru) {
            $kelasIds = $user->kelasMengajar()->pluck('kelas.id_kelas');
        } elseif ($user instanceof Siswa) {
            $kelasIds = $user->kelasBelajar()->pluck('kelas.id_kelas');
        } else {
            return response()->json(['message' => 'Hanya akun guru atau siswa yang dapat mengakses materi.'], 403);
        }

        $materi = Materi::with(['guru:guru.id_guru,nama', 'kelas:kelas.id_kelas,nama'])
            ->whereIn('id_kelas', $kelasIds)
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'message' => 'Berhasil mengambil daftar materi',
            'data' => $materi,
        ], 200);
    }

    // Menampilkan detail materi berdasarkan ID
    public function show(Request $request, $id)
    {
        $materi = Materi::with('kelas')->find($id);

        if (! $materi) {
            return response()->json([
                'message' => 'Materi tidak ditemukan'
            ], 404);
        }
        if (! $this->canAccess($request->user(), $materi)) {
            return response()->json(['message' => 'Anda tidak memiliki akses ke materi ini.'], 403);
        }

        return response()->json([
            'message' => 'Berhasil mengambil detail materi',
            'data'    => $materi
        ], 200);
    }

    // Menambahkan materi (khusus Guru)
    public function store(Request $request)
    {
        $guru = $request->user();

        if (! $guru instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat menambahkan materi.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'judul'      => 'required|string|max:100',
            'id_kelas'   => 'required|integer|exists:kelas,id_kelas',
            'deskripsi'  => 'nullable|string',
            'file'       => $this->fileRules(true),
        ], self::VALIDATION_MESSAGES);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }
        if (! $guru->kelasMengajar()->where('kelas.id_kelas', $request->id_kelas)->exists()) {
            return response()->json(['message' => 'Pilih kelas yang Anda ajar.'], 403);
        }

        $file = $request->file('file');
        if (! $file || ! $file->isValid()) {
            return response()->json([
                'message' => 'File materi gagal diunggah. Coba lagi atau gunakan file yang lebih kecil.'
            ], 422);
        }

        $filePath = $this->storeMateriFile($file);
        if (! $filePath) {
            return response()->json([
                'message' => 'File materi gagal disimpan. Pastikan folder storage/app/private/materi dapat ditulis.'
            ], 500);
        }

        try {
            $materi = Materi::create([
                'id_guru'   => $guru->id_guru,
                'id_kelas'  => $request->id_kelas,
                'judul'     => $request->judul,
                'deskripsi' => $request->input('deskripsi') ?? '',
                'file_path' => $filePath,
                'file_name' => $file->getClientOriginalName(),
                'file_mime' => $this->resolveMime($file),
            ]);
        } catch (\Throwable $exception) {
            $this->deleteMateriFile($filePath);
            throw $exception;
        }

        return response()->json([
            'message' => 'Materi berhasil ditambahkan',
            'data'    => $materi
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $guru = $request->user();
        if (! $guru instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat memperbarui materi.'
            ], 403);
        }

        $materi = Materi::find($id);
        if (! $materi) {
            return response()->json([
                'message' => 'Materi tidak ditemukan'
            ], 404);
        }

        if ($materi->id_guru !== $guru->id_guru) {
            return response()->json([
                'message' => 'Anda hanya dapat memperbarui materi yang dibuat oleh akun sendiri.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'judul'     => 'required|string|max:100',
            'id_kelas'  => 'required|integer|exists:kelas,id_kelas',
            'deskripsi' => 'nullable|string',
            'file'      => array_merge(['sometimes'], $this->fileRules(false)),
        ], self::VALIDATION_MESSAGES);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $validated = $validator->validated();
        if (! $guru->kelasMengajar()->where('kelas.id_kelas', $validated['id_kelas'])->exists()) {
            return response()->json(['message' => 'Pilih kelas yang Anda ajar.'], 403);
        }
        $data = [
            'id_kelas' => $validated['id_kelas'],
            'judul' => $validated['judul'],
            'deskripsi' => $validated['deskripsi'] ?? '',
        ];
        $oldFilePath = $materi->file_path;

        if ($request->hasFile('file')) {
            $file = $request->file('file');
            if (! $file || ! $file->isValid()) {
                return response()->json([
                    'message' => 'File materi gagal diunggah. Coba lagi atau gunakan file yang lebih kecil.'
                ], 422);
            }

            $newFilePath = $this->storeMateriFile($file);
            if (! $newFilePath) {
                return response()->json([
                    'message' => 'File materi gagal disimpan. Pastikan folder storage/app/private/materi dapat ditulis.'
                ], 500);
            }

            $data += [
                'file_path' => $newFilePath,
                'file_name' => $file->getClientOriginalName(),
                'file_mime' => $this->resolveMime($file),
            ];
        }

        try {
            $materi->update($data);
        } catch (\Throwable $exception) {
            if (isset($newFilePath)) {
                $this->deleteMateriFile($newFilePath);
            }
            throw $exception;
        }

        if (isset($newFilePath) && $oldFilePath) {
            $this->deleteMateriFile($oldFilePath);
        }

        return response()->json([
            'message' => 'Materi berhasil diperbarui',
            'data'    => $materi
        ], 200);
    }

    public function file(Request $request, $id)
    {
        $materi = Materi::find($id);
        if (! $materi || ! $materi->file_path) {
            return response()->json([
                'message' => 'File materi tidak ditemukan.'
            ], 404);
        }
        if (! $this->canAccess($request->user(), $materi)) {
            return response()->json(['message' => 'Anda tidak memiliki akses ke file materi ini.'], 403);
        }

        $absolutePath = $this->materiAbsolutePath($materi->file_path);
        if ($absolutePath === null) {
            return response()->json([
                'message' => 'File materi tidak tersedia.'
            ], 404);
        }

        return response()->file($absolutePath, [
            'Content-Type' => $materi->file_mime ?: 'application/octet-stream',
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    // Menghapus materi (khusus Guru)
    public function destroy(Request $request, $id)
    {
        $guru = $request->user();
        if (! $guru instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat menghapus materi.'
            ], 403);
        }

        $materi = Materi::find($id);

        if (! $materi) {
            return response()->json([
                'message' => 'Materi tidak ditemukan'
            ], 404);
        }

        if ($materi->id_guru !== $guru->id_guru) {
            return response()->json([
                'message' => 'Anda hanya dapat menghapus materi yang dibuat oleh akun sendiri.'
            ], 403);
        }

        $filePath = $materi->file_path;
        $materi->delete();
        $this->deleteMateriFile($filePath);

        return response()->json([
            'message' => 'Materi berhasil dihapus'
        ], 200);
    }

    private function canAccess($user, Materi $materi): bool
    {
        if ($user instanceof Guru) {
            return $user->kelasMengajar()
                ->where('kelas.id_kelas', $materi->id_kelas)
                ->exists();
        }

        if ($user instanceof Siswa) {
            return $user->kelasBelajar()
                ->where('kelas.id_kelas', $materi->id_kelas)
                ->exists();
        }

        return false;
    }
}
