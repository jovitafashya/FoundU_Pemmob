import 'package:get/get.dart'; // GetX menyediakan registrasi dependency yang bisa dipakai lintas halaman.

import '../controllers/foundu_controller.dart'; // Controller utama untuk akun dan data barang.

/// Mendaftarkan controller bersama sebelum route aplikasi dibuka.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Dipanggil GetX sebelum halaman awal dibangun.
    if (!Get.isRegistered<FoundUController>()) {
      // Cegah controller terdaftar dua kali.
      Get.put(
        FoundUController(),
        permanent: true,
      ); // Buat satu controller global dan jangan hapus saat pindah route.
    }
  }
}
