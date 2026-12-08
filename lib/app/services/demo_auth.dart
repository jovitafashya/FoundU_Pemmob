/// Kredensial admin tetap untuk demonstrasi lokal.
abstract final class DemoAuth {
  static const adminEmail = 'admin@foundu.ac.id';
  static const adminPassword = 'admin123';

  static bool isAdminEmail(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    return normalizedEmail == adminEmail;
  }

  static bool isAdmin(String email, String password) =>
      isAdminEmail(email) && password == adminPassword;
}
