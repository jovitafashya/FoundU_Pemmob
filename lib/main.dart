import 'package:flutter/material.dart'; // Paket utama buat menyusun tampilan aplikasi.
import 'package:get/get.dart'; // GetX dipakai buat navigasi dan mengakses controller.
import 'package:hive_flutter/hive_flutter.dart'; // Hive dipakai buat menyimpan data secara lokal.

import 'app/bindings/app_binding.dart'; // Daftarkan controller sebelum halaman dipakai.
import 'app/routes/app_pages.dart'; // Hubungkan nama route dengan halaman yang dibuka.
import 'app/routes/app_routes.dart'; // Simpan nama route supaya konsisten di aplikasi.
import 'app/theme/app_theme.dart'; // Pakai warna dan gaya yang sama di setiap halaman.
import 'app/services/foundu_storage.dart'; // Akses fungsi untuk membaca dan menyimpan data lokal.
import 'app/views/startup_view.dart'; // Tampilkan layar sementara saat data disiapkan.

/// Tampilkan layar pembuka selagi plugin dan penyimpanan lokal disiapkan.
void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Siapkan Flutter dulu sebelum plugin dipanggil.
  runApp(const FoundUBootstrap()); // Mulai aplikasi dari layar persiapan.
}

class FoundUBootstrap extends StatefulWidget {
  const FoundUBootstrap({
    super.key,
  }); // Key ini membantu Flutter mengenali widget saat diperbarui.

  @override
  State<FoundUBootstrap> createState() => _FoundUBootstrapState(); // Pasangkan widget dengan state loading-nya.
}

class _FoundUBootstrapState extends State<FoundUBootstrap> {
  bool _ready = false; // Jadi true kalau persiapan data sudah selesai.
  String? _error; // Menyimpan pesan kalau proses persiapan gagal.

  @override
  void initState() {
    super.initState(); // Jalankan proses bawaan dari State.
    _initialize(); // Mulai siapkan Hive sejak layar pertama dibuat.
  }

  Future<void> _initialize() async {
    // Siapkan penyimpanan lokal sebelum halaman utama dibuka.
    setState(
      () => _error = null,
    ); // Hapus pesan error lama sebelum mencoba lagi.
    try {
      await Hive.initFlutter(); // Hubungkan Hive ke platform yang sedang dijalankan.
      await FoundUStorage.init(); // Buka tempat penyimpanan dan siapkan data FoundU.
      if (mounted) {
        setState(
          () => _ready = true,
        ); // Tampilkan aplikasi utama kalau widget-nya masih aktif.
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString(),
        ); // Simpan error supaya bisa ditampilkan di layar awal.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return const MyApp(); // Kalau data sudah siap, lanjut ke aplikasi utama.
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Sembunyikan label debug Flutter.
      theme: AppTheme
          .light, // Samakan tampilan layar persiapan dengan tema FoundU.
      home: StartupView(
        error: _error,
        onRetry: _initialize,
      ), // Tampilkan loading, atau tombol coba ulang kalau ada error.
    );
  }
}

/// Widget akar: tema, binding awal, dan route aplikasi.
class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  }); // Widget utama ini tidak perlu menyimpan state sendiri.

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // Konfigurasi ini jadi akar halaman dan navigasi aplikasi.
      title: 'FoundU — Lost & Found UNSOED',
      debugShowCheckedModeBanner: false, // Sembunyikan label debug Flutter.
      theme: AppTheme.light, // Terapkan tema yang sama ke semua halaman.
      initialBinding:
          AppBinding(), // Siapkan controller sebelum halaman pertama dibuat.
      initialRoute:
          AppRoutes.home, // Mulai aplikasi dari halaman barang temuan.
      getPages:
          AppPages.pages, // Beri tahu GetX halaman apa saja yang bisa dibuka.
    );
  }
}
