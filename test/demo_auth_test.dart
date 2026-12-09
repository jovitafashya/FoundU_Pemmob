import 'package:flutter_test/flutter_test.dart'; // Fungsi untuk menjalankan dan memeriksa hasil test.
import 'package:foundu/app/services/demo_auth.dart'; // Logika login admin yang sedang diuji.

void main() {
  group('DemoAuth', () {
    // Kumpulkan test yang khusus memeriksa login demo.
    test('accepts the configured admin credentials', () {
      // Email dan password admin yang benar harus berhasil dikenali.
      expect(DemoAuth.isAdmin('admin@foundu.ac.id', 'admin123'), isTrue);
    });

    test('rejects a wrong password and other admin-like email addresses', () {
      // Password salah tidak boleh mendapat akses admin.
      expect(DemoAuth.isAdmin('admin@foundu.ac.id', 'wrongpass'), isFalse);
      // Alamat email bantuan bukan alamat untuk login admin.
      expect(DemoAuth.isAdmin('foundu@admin.ac.id', 'wrongpass'), isFalse);
      expect(DemoAuth.isAdmin('foundu@admin.ac.id', 'admin123'), isFalse);
      // Email mahasiswa yang mirip admin tetap tidak boleh dianggap akun admin.
      expect(DemoAuth.isAdmin('admin1@mhs.unsoed.ac.id', 'admin123'), isFalse);
    });

    test('normalizes admin email whitespace and casing', () {
      // Spasi di ujung dan huruf besar-kecil tidak mengubah hasil login.
      expect(DemoAuth.isAdmin('  ADMIN@FOUNDU.AC.ID ', 'admin123'), isTrue);
    });
  });
}
