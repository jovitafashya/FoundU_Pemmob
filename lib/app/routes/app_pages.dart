import 'package:get/get.dart'; // GetX dipakai buat mendaftarkan halaman dan mengecek controller.

import '../bindings/app_binding.dart'; // Siapkan controller saat halaman utama dibuka.
import '../controllers/foundu_controller.dart'; // Cek status admin sebelum membuka halaman admin.
import '../views/admin_view.dart'; // Halaman utama untuk admin.
import '../views/detail_view.dart'; // Halaman detail barang.
import '../views/home_view.dart'; // Halaman daftar barang yang ditemukan.
import '../views/login_view.dart'; // Halaman untuk masuk ke akun.
import '../views/profile_view.dart'; // Halaman profil mahasiswa.
import '../views/register_view.dart'; // Halaman untuk membuat akun baru.
import '../views/report_view.dart'; // Form untuk melaporkan barang temuan.
import 'app_routes.dart'; // Nama route disimpan di satu file biar konsisten.

// Daftar hubungan antara alamat route dan halaman yang harus ditampilkan.
abstract class AppPages {
  static final pages = [
    // GetX membaca daftar ini saat pengguna pindah halaman.
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
    ), // Route untuk halaman login.
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
    ), // Route untuk pendaftaran akun.
    GetPage(
      name: AppRoutes.home, // Route halaman utama.
      page: () => const HomeView(), // Tampilkan daftar barang temuan.
      binding: AppBinding(), // Siapkan controller yang dipakai halaman utama.
    ),
    GetPage(
      name: AppRoutes.report,
      page: () => const ReportView(),
    ), // Route untuk form laporan barang.
    GetPage(
      name: AppRoutes.detail,
      page: () => const DetailView(),
    ), // Route untuk melihat detail barang.
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
    ), // Route untuk membuka profil.
    GetPage(
      name: AppRoutes.admin, // Route khusus dashboard admin.
      page: () => Get.find<FoundUController>().isAdmin.value
          ? const AdminView() // Kalau akun yang aktif admin, buka dashboard.
          : const LoginView(), // Kalau bukan admin, arahkan ke halaman login.
    ),
  ];
}
