/// Kredensial admin tetap untuk demonstrasi lokal.
abstract final class DemoAuth {
  static const adminEmail = 'admin@mhs.unsoed.ac.id';
  static const adminPassword = 'admin123';

  static bool isAdmin(String email, String password) =>
      email.trim().toLowerCase() == adminEmail && password == adminPassword;
}
