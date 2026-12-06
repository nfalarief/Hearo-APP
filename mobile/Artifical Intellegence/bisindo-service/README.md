# BISINDO Detection Service

Paket ini berisi layanan Flask untuk menjalankan model BISINDO A–Z dan model objek umum. Dataset training tidak disertakan.

## Isi paket

- `app.py`: halaman demo dan API inferensi.
- `models/bisindo_alphabet_10000_best.pt`: bobot terbaik dari fine-tuning dataset gabungan 10.000 gambar.
- `models/yolov8n.pt`: model objek COCO yang dipakai endpoint saat ini.
- `requirements.txt`, `static/`, `templates/`: runtime dan halaman demo.

## Menjalankan untuk pengembangan

Gunakan Python 3.10 atau 3.11:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
python app.py
```

API lokal tersedia di `http://127.0.0.1:5000`.

## API untuk Laravel/Flutter

- `GET /api/status`: memeriksa ketersediaan model.
- `POST /api/detect`: kirim gambar sebagai `multipart/form-data` dengan field `frame` (JPEG/PNG, maksimal 5 MB).

Contoh respons:

```json
{
  "width": 640,
  "height": 480,
  "detections": [
    {"kind": "bisindo", "label": "A", "confidence": 0.93, "box": [100.0, 80.0, 250.0, 300.0]}
  ],
  "device": "cpu"
}
```

Laravel dapat meneruskan frame kamera ke layanan Python ini, kemudian mengirim JSON hasilnya ke Flutter. Untuk pengujian lokal, Laravel dan layanan Python dapat berjalan pada komputer yang sama. Untuk deployment produksi, jalankan Flask menggunakan WSGI server di belakang reverse proxy; jangan gunakan server development Flask sebagai server produksi. Jika keduanya ditempatkan di jaringan/container berbeda, sesuaikan alamat layanan dan konfigurasi jaringan.

## Sumber dan lisensi

Dataset training berasal dari sumber berikut, masing-masing berlisensi CC BY 4.0. Pertahankan atribusi sumber saat membagikan model:

- RuangIsyarat v8: https://universe.roboflow.com/amel-tcujy/ruangisyarat/dataset/8
- BISINDO Sign Language Detection v10: https://universe.roboflow.com/yoshi-virgiawan-yzs4j/bisindo-sign-language-detection/dataset/10
- BISINDO+ v9: https://universe.roboflow.com/war-s1/bisindo-hglmf/dataset/9

Perangkat lunak dan model Ultralytics YOLO tunduk pada ketentuan lisensi Ultralytics. Sebelum membuat repository publik atau mendistribusikan/menjalankan layanan, tinjau ketentuan lisensi resmi: https://www.ultralytics.com/license. Untuk kepatuhan AGPL, lisensi aplikasi/repository perlu ditentukan secara sadar; jangan menambahkan lisensi proyek yang berbeda tanpa memeriksanya.
