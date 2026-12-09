import 'package:flutter/material.dart'; // Widget dasar dan fungsi untuk menjalankan aplikasi Flutter.
import 'package:get/get.dart'; // Navigasi halaman dan pengelolaan dependency aplikasi.
import 'package:hive_flutter/hive_flutter.dart'; // Inisialisasi penyimpanan Hive di Flutter Web.

import 'app/bindings/app_binding.dart'; // Mendaftarkan controller global.
import 'app/routes/app_pages.dart'; // Daftar pasangan route dan halaman aplikasi.
import 'app/routes/app_routes.dart'; // Konstanta nama route.
import 'app/theme/app_theme.dart'; // Tema visual aplikasi.
import 'app/services/foundu_storage.dart'; // Fungsi penyimpanan data lokal.
import 'app/views/startup_view.dart'; // Tampilan selama inisialisasi berlangsung.

/// Tampilkan layar pembuka selagi plugin dan penyimpanan lokal disiapkan.
void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Siapkan Flutter sebelum plugin digunakan.
  runApp(const FoundUBootstrap()); // Mulai aplikasi dari widget bootstrap.
}

class FoundUBootstrap extends StatefulWidget {
  const FoundUBootstrap({
    super.key,
  }); // Terima key opsional dari framework Flutter.

  @override
  State<FoundUBootstrap> createState() => _FoundUBootstrapState(); // Buat state untuk status persiapan aplikasi.
}

class _FoundUBootstrapState extends State<FoundUBootstrap> {
  bool _ready = false; // Penanda bahwa penyimpanan telah siap.
  String? _error; // Pesan jika persiapan aplikasi gagal.

  @override
  void initState() {
    super.initState(); // Jalankan inisialisasi bawaan State.
    _initialize(); // Mulai membuka Hive saat layar awal dibuat.
  }

  Future<void> _initialize() async {
    // Persiapkan database lokal sebelum membuka halaman utama.
    setState(
      () => _error = null,
    ); // Bersihkan pesan error dari percobaan sebelumnya.
    try {
      await Hive.initFlutter(); // Aktifkan Hive untuk platform yang sedang dijalankan.
      await FoundUStorage.init(); // Buka box Hive dan siapkan data awal.
      if (mounted) {
        setState(
          () => _ready = true,
        ); // Pindah ke aplikasi utama jika widget masih aktif.
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString(),
        ); // Simpan error agar layar awal dapat menampilkan pesan.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return const MyApp(); // Tampilkan aplikasi setelah seluruh persiapan selesai.
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hilangkan banner debug.
      theme: AppTheme.light, // Gunakan tema warna FoundU.
      home: StartupView(
        error: _error,
        onRetry: _initialize,
      ), // Tampilkan loading atau tombol coba ulang.
    );
  }
}

/// Widget akar: tema, binding awal, dan route aplikasi.
class MyApp extends StatelessWidget {
  const MyApp({super.key}); // Akar aplikasi utama tidak menyimpan state lokal.

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FoundU — Lost & Found UNSOED',
      debugShowCheckedModeBanner: false, // Hilangkan penanda debug Flutter.
      theme: AppTheme.light, // Terapkan tema konsisten pada semua halaman.
      initialBinding:
          AppBinding(), // Daftarkan controller sebelum route dimuat.
      initialRoute: AppRoutes.home, // Buka daftar barang sebagai halaman awal.
      getPages: AppPages.pages, // Pasang daftar navigasi GetX.
    );
  }
}
