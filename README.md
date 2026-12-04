# FoundU — Lost & Found UNSOED

Aplikasi Flutter untuk melaporkan, mencari, dan mengelola barang temuan di lingkungan Universitas Jenderal Soedirman.

## Fitur

- Login mahasiswa dengan validasi email `@mhs.unsoed.ac.id` dan akses dashboard admin untuk demo.
- Pencarian barang, filter kategori dan status, detail barang, tanggal/waktu, lokasi, titik pengambilan, dan pelapor.
- Pelaporan barang dengan validasi form, pilih foto dari galeri/file, klaim barang, serta laporan moderasi.
- Profil mahasiswa dan pengelolaan kategori/titik pengambilan, statistik, status, serta data barang oleh admin.
- CRUD lokal menggunakan Hive; laporan awal contoh dimuat otomatis untuk kebutuhan presentasi.

## Struktur MVC

```text
lib/
├── main.dart
└── app/
    ├── bindings/       # Dependency GetX
    ├── controllers/    # State reaktif dan aturan aplikasi
    ├── models/         # Model data barang
    ├── routes/         # Nama route dan GetPage
    ├── services/       # Penyimpanan Hive
    ├── theme/          # Warna dan komponen tema
    └── views/
        ├── admin_view.dart          # Navigasi panel admin
        ├── admin/                    # Dashboard, katalog, moderasi, barang
        ├── home_view.dart            # Pencarian barang mahasiswa
        ├── report_view.dart          # Form laporan temuan
        ├── register_view.dart        # Form pendaftaran
        └── widgets/                  # Komponen UI dan pemilih foto
```

## CRUD

- Kategori dan titik pengambilan: tambah, lihat, edit, hapus.
- Barang: laporan mahasiswa menambah data; mahasiswa dan admin melihat data; admin mengubah status atau menghapus barang.
- Foto barang ikut disimpan di Hive dan ditampilkan pada kartu serta halaman detail.
- Data barang, foto, kategori, titik, profil, dan moderasi disimpan lokal di perangkat dengan Hive.

Untuk mempelajari cuplikan MVC, GetX, CRUD, dan alur foto sebelum presentasi, lihat [Panduan Presentasi](PANDUAN_PRESENTASI.md).

## Menjalankan di laptop

Siapkan [Flutter SDK](https://docs.flutter.dev/get-started/install) yang sesuai dengan sistem operasi dan Android Studio (untuk Android). Pastikan perintah `flutter` tersedia di terminal dan jalankan `flutter doctor` untuk memeriksa instalasi.

Clone repository, masuk ke folder proyek, lalu unduh dependensi:

```bash
git clone https://github.com/jovitafashya/FoundU_Pemmob.git
cd FoundU_Pemmob
flutter pub get
```

Jalankan aplikasi pada perangkat atau emulator yang terdeteksi:

```bash
flutter devices
flutter run
```

Untuk menjalankan versi web, aktifkan Chrome lalu pilih Chrome sebagai device atau gunakan `flutter run -d chrome`. Android memerlukan Android SDK dan emulator/perangkat dengan USB debugging. File `android/local.properties` dibuat oleh Flutter secara lokal dan tidak perlu disalin dari komputer lain.

Masuk sebagai mahasiswa dengan alamat berakhiran `@mhs.unsoed.ac.id` dan password minimal enam karakter. Untuk dashboard admin demo, gunakan email `admin@mhs.unsoed.ac.id` dan password `admin123`. Email admin tersebut tidak dapat dipakai untuk mendaftar sebagai mahasiswa. Data disimpan di perangkat menggunakan Hive.

> Catatan presentasi: kredensial admin pada versi demo ditetapkan di aplikasi dan bukan autentikasi aman untuk produksi. Untuk pemakaian nyata, gunakan autentikasi backend (misalnya Supabase Auth) serta atur kebijakan aksesnya.
