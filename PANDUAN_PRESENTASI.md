# Panduan Presentasi FoundU

Panduan ini membantu menjelaskan struktur project dan menemukan cuplikan kode saat dosen bertanya.

## Alur aplikasi

```text
main.dart
  └── GetMaterialApp dan daftar route
       └── View menerima aksi pengguna
            └── GetX Controller mengolah data
                 └── Model mewakili barang
                      └── FoundUStorage membaca/menyimpan Hive
```

## Cara menjelaskan MVC

| Bagian | Tanggung jawab | Contoh file |
| --- | --- | --- |
| Model | Bentuk dan konversi data barang | `lib/app/models/found_item.dart` |
| View | Halaman dan widget yang dilihat pengguna | `lib/app/views/home_view.dart` |
| Controller | State reaktif dan aturan aplikasi | `lib/app/controllers/foundu_controller.dart` |
| Service | Akses database Hive | `lib/app/services/foundu_storage.dart` |

Contoh alur saat mahasiswa melapor: `ReportView` mengambil input, memanggil `FoundUController.addItem`, controller membuat `FoundItem`, lalu `FoundUStorage.saveItem` menyimpannya.

## Cuplikan penting

### 1. Menyiapkan Hive dan menjalankan aplikasi

Buka `lib/main.dart`. Sebelum widget aplikasi dimulai, Hive diinisialisasi dan box dibuka:

```dart
await Hive.initFlutter();
await FoundUStorage.init();
runApp(const MyApp());
```

**Jika ditanya kenapa urutannya begitu:** aplikasi perlu membuka database sebelum controller membaca data awal.

### 2. Data barang dan CRUD Hive

Di `lib/app/models/found_item.dart`, `FoundItem` menyimpan nama, deskripsi, kategori, lokasi, status, dan foto. `toMap()` mengubah object menjadi bentuk yang dapat disimpan Hive; `fromMap()` membentuk object kembali saat data dibaca.

Di `lib/app/services/foundu_storage.dart`, operasi dasar ada pada fungsi `items`, `saveItem`, dan `deleteItem`:

```dart
static Future<void> saveItem(FoundItem item) =>
    _items.put(item.id, item.toMap());

static Future<void> deleteItem(String id) => _items.delete(id);
```

**CRUD pada aplikasi:** kategori dan titik pengambilan mendukung tambah, baca, edit, hapus. Barang dibuat dari form laporan, dibaca di daftar/detail, statusnya dapat diubah admin, dan dapat dihapus.

### 3. GetX dan state reaktif

`FoundUController` menyimpan daftar yang diamati GetX:

```dart
final items = <FoundItem>[].obs;
```

Widget `Obx` pada view membangun ulang tampilan ketika nilai yang dibacanya berubah. Contoh pencarian dan filter ada di getter `filteredItems` pada controller dan pemakaiannya di `home_view.dart`.

**Jika ditanya fungsi controller:** view meneruskan aksi pengguna; controller menjalankan aturan dan memperbarui state/data.

### 4. Alur unggah foto

`lib/app/views/widgets/photo_picker_field.dart` memakai `ImagePicker` untuk membuka galeri atau pemilih file. Foto diperkecil, dibaca menjadi byte, kemudian dikirim ke `ReportView`. Controller menyimpan byte foto pada model, dan Hive menyimpannya bersama barang. Komponen `ItemArtwork` menampilkan foto pada kartu dan halaman detail.

### 5. Navigasi GetX

Nama route tersimpan di `lib/app/routes/app_routes.dart`, sedangkan pasangan route dan view ada di `app_pages.dart`. Contohnya, tombol lapor memakai `Get.toNamed(AppRoutes.report)`.

## Pertanyaan yang mungkin muncul

**Apakah login sudah memakai autentikasi server?** Belum. Ini mode demo: gunakan `admin@foundu.ac.id` dengan password `admin123` untuk membuka dashboard admin. Email admin tidak memerlukan akhiran `@mhs.unsoed.ac.id`. Kredensial ditetapkan di aplikasi dan tidak aman untuk produksi. Supabase Auth belum dikonfigurasi.

**Apakah data tersinkron ke semua HP?** Belum. Hive menyimpan data lokal di perangkat/browser yang menjalankan aplikasi.

**Apa peran GetX di project ini?** State reaktif (`.obs`/`Obx`), dependency controller (`Get.put`/`Get.find`), dan navigasi route (`Get.toNamed`).

**Bagaimana foto tetap ada setelah aplikasi ditutup?** Byte foto disimpan pada record Hive, bukan hanya disimpan sementara di widget form.

## Urutan demo yang disarankan

1. Masuk sebagai mahasiswa, cari dan filter barang.
2. Buka detail barang dan lihat status serta titik pengambilan.
3. Buat laporan dengan memilih foto dari file.
4. Masuk ke admin, tunjukkan dashboard dan CRUD kategori/titik.
5. Tunjukkan status barang serta halaman moderasi.
