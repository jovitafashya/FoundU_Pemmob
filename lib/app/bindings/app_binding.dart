import 'package:get/get.dart'; // GetX dipakai buat mengatur controller dan dependency.

import '../controllers/foundu_controller.dart'; // Ini controller utama untuk akun dan barang.

/// Di sini controller utama disiapkan sebelum halaman aplikasi dibuka.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    // GetX menjalankan bagian ini sebelum membuat halaman awal.
    if (!Get.isRegistered<FoundUController>()) {
      // Cek dulu supaya controller tidak dibuat dua kali.
      Get.put(
        FoundUController(),
        permanent: true,
      ); // Simpan satu controller yang tetap dipakai saat pindah halaman.
    }
  }
}
