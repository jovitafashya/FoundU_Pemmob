# Pembagian Presentasi FoundU untuk 4 Orang

Durasi yang disarankan: sekitar 3 menit per orang. Saat menjelaskan, buka file yang disebutkan dan tunjukkan fungsi atau widget yang relevan.

## Ringkasan pembagian

| Presenter | Materi | File utama | Tingkat kesulitan |
| --- | --- | --- | --- |
| 1 | Pembukaan, tujuan, dan bentuk data barang | `lib/app/models/found_item.dart`, `lib/app/models/pickup_point.dart` | Paling mudah |
| 2 | Login, daftar, role admin, dan navigasi | `lib/app/services/demo_auth.dart`, `lib/app/views/login_view.dart`, `lib/app/views/register_view.dart`, `lib/app/routes/app_pages.dart` | Menengah |
| 3 | Alur mahasiswa: cari, filter, lihat detail, dan lapor | `lib/app/views/home_view.dart`, `lib/app/views/detail_view.dart`, `lib/app/views/report_view.dart`, `lib/app/controllers/foundu_controller.dart` | Menengah |
| 4 | Penyimpanan Hive dan fitur admin | `lib/app/services/foundu_storage.dart`, `lib/app/views/admin_view.dart`, folder `lib/app/views/admin/` | Menengah–lanjut |

Urutan alur aplikasi: **model barang → login/navigasi → fitur mahasiswa → penyimpanan dan pengelolaan admin**.

## Presenter 1 — pembukaan dan model data (paling mudah)

### Yang dibuka di editor

1. `lib/app/models/found_item.dart`
2. `lib/app/models/pickup_point.dart`

### Naskah singkat

> “FoundU adalah aplikasi lost and found untuk lingkungan Universitas Jenderal Soedirman. Aplikasi ini membantu mahasiswa melihat barang temuan dan melaporkan barang yang ditemukan supaya informasi barang dan tempat pengambilannya lebih teratur. Saya menjelaskan bentuk data yang dipakai aplikasi. Satu barang diwakili oleh class `FoundItem`, yang memiliki data seperti nama, deskripsi, kategori, lokasi ditemukan, titik pengambilan, email pelapor, waktu ditemukan, foto, dan status. `PickupPoint` mewakili nama titik pengambilan beserta alamatnya. Pemisahan ini membuat data barang dan data lokasi mudah dipakai kembali oleh halaman lain.”

### Kalau ditanya

- **Apa itu model?** Bentuk/struktur data yang dipakai aplikasi.
- **Kenapa `FoundItem` memakai banyak field?** Karena setiap informasi tersebut diperlukan untuk menampilkan kartu, detail, status, atau menyimpan barang.
- **Apa fungsi `toMap()` dan `fromMap()`?** Mengubah object menjadi Map untuk disimpan, lalu membentuk object kembali saat data dibaca.
- **Foto disimpan sebagai apa?** Byte gambar opsional (`Uint8List`), kemudian bisa ditampilkan lagi oleh aplikasi.

## Presenter 2 — login, pendaftaran, dan navigasi

### Yang dibuka di editor

1. `lib/app/services/demo_auth.dart`
2. `lib/app/views/login_view.dart` dan `register_view.dart`
3. `lib/app/routes/app_routes.dart` dan `app_pages.dart`
4. Jika perlu: `lib/app/controllers/foundu_controller.dart`, fungsi `signIn`, `requireAuthentication`, dan `logout`.

### Naskah singkat

> “Katalog dapat dilihat tanpa login. Login diminta ketika pengguna akan memakai fitur yang memerlukan akun. Pendaftaran memvalidasi nama, email kampus, dan password. Pemeriksaan akun admin demo berada di `DemoAuth`; setelah login, controller mengarahkan admin ke dashboard dan mahasiswa ke halaman yang sesuai. Nama route dan pasangan halaman disimpan terpisah di `app_routes.dart` dan `app_pages.dart`. Navigasi menggunakan GetX, contohnya `Get.toNamed`.”

### Kalau ditanya

- **Apakah login sudah memakai server/Supabase?** Belum. Autentikasi saat ini adalah mode demo yang diperiksa di aplikasi.
- **Kenapa katalog bisa dibuka tanpa akun?** Agar pengguna bisa mencari barang dahulu; login baru diminta saat masuk ke fitur berinteraksi.
- **Teknologi navigasinya apa?** GetX route (`GetPage`, `Get.toNamed`, dan `Get.offAllNamed`).
- **Apakah kredensial demo aman untuk produksi?** Tidak. Untuk produksi perlu backend authentication dan aturan akses server.

## Presenter 3 — fitur mahasiswa

### Yang dibuka di editor

1. `lib/app/views/home_view.dart` untuk daftar, pencarian, dan filter.
2. `lib/app/views/detail_view.dart` untuk informasi barang, email pelapor, dan klaim.
3. `lib/app/views/report_view.dart` untuk formulir laporan, foto, dan titik pengambilan.
4. `lib/app/views/widgets/photo_picker_field.dart` untuk pemilihan foto.
5. Jika ditanya aturan data: `lib/app/controllers/foundu_controller.dart`, fungsi `filteredItems`, `addItem`, dan `claimItem`.

### Naskah singkat

> “Mahasiswa dapat mencari barang berdasarkan kata kunci dan mempersempit hasil dengan kategori atau status. Dari kartu barang, halaman detail menampilkan ciri, lokasi, status, dan email kampus pelapor. Email dapat diketuk untuk membuka penulisan email. Hanya akun yang emailnya cocok dengan email pelapor yang boleh menandai barang sudah diambil. Form laporan menerima informasi barang, foto opsional, dan titik pengambilan. Pilihan titik yang tersedia adalah Gedung A Fakultas Teknik, UPT Unsoed, Gedung B Feb, atau Lainnya untuk mengetik tempat sendiri.”

### Kalau ditanya

- **Pencarian dan filter diproses di mana?** Getter `filteredItems` pada `FoundUController`; hasilnya ditampilkan oleh `HomeView` secara reaktif dengan `Obx`.
- **Bagaimana foto dipilih?** `ImagePicker` membuka galeri/pemilih file, hasilnya dibaca sebagai byte dan diteruskan ke form laporan.
- **Kenapa orang lain tidak dapat mengklaim barang?** `claimItem` membandingkan email pengguna yang login dengan email pelapor.
- **Apa yang terjadi saat email diketuk?** Aplikasi membuka Gmail compose di web atau aplikasi email pada perangkat, dengan alamat penerima terisi.

## Presenter 4 — Hive dan panel admin

### Yang dibuka di editor

1. `lib/main.dart` untuk urutan inisialisasi Hive sebelum aplikasi berjalan.
2. `lib/app/services/foundu_storage.dart` untuk operasi simpan/baca/hapus dan data demo.
3. `lib/app/views/admin_view.dart` untuk navigasi panel admin.
4. `lib/app/views/admin/admin_dashboard_view.dart`, `admin_items_view.dart`, `admin_catalog_view.dart`, dan `admin_moderation_view.dart` sesuai demo.
5. Jika ditanya alur perubahan: fungsi terkait pada `FoundUController`.

### Naskah singkat

> “FoundU memakai Hive sebagai penyimpanan lokal. Saat aplikasi dimulai, Hive dibuka lebih dahulu, baru controller membaca data. `FoundUStorage` menjadi lapisan untuk menyimpan dan membaca data; controller menghubungkan operasi tersebut dengan UI. Panel admin menyediakan ringkasan, pengelolaan barang, kategori, dan titik pengambilan. Jadi data demo tersimpan pada perangkat yang menjalankan aplikasi, bukan tersinkron otomatis ke semua perangkat.”

### Kalau ditanya

- **Database-nya apa?** Hive, penyimpanan lokal pada perangkat/browser.
- **Apakah data satu perangkat otomatis muncul di perangkat lain?** Tidak; belum ada sinkronisasi backend.
- **Apa itu CRUD?** Create, Read, Update, Delete: tambah, baca, ubah, dan hapus data.
- **Kenapa Hive dibuka sebelum controller membaca data?** Agar box/penyimpanan siap sebelum data awal diminta.

## Pertanyaan umum untuk semua presenter

- **Framework:** Flutter.
- **State management dan navigasi:** GetX, memakai `.obs`, `Obx`, dependency injection, dan route.
- **Penyimpanan:** Hive lokal.
- **Pola kode:** pemisahan model, view, controller, dan service; ini membantu membedakan data, tampilan, aturan, dan penyimpanan.
- **Batasan versi demo:** login belum memakai backend dan data belum tersinkron antarperangkat.

## Saran saat demo

1. Orang 1 menjelaskan model sambil menunjuk contoh barang pada aplikasi.
2. Orang 2 menunjukkan katalog publik, lalu login/daftar dan alur admin.
3. Orang 3 mendemokan pencarian/filter, detail/email, lalu form laporan.
4. Orang 4 menunjukkan dashboard dan pengelolaan data; tutup dengan penjelasan Hive lokal.

Setiap presenter cukup fokus pada file bagiannya. Bila ditanya lintas bagian, jelaskan alurnya: **view menerima aksi → controller menjalankan aturan → model membawa data → service menyimpan ke Hive**.
