import 'package:flutter_test/flutter_test.dart';
import 'package:foundu/app/services/demo_auth.dart';

void main() {
  group('DemoAuth', () {
    test('accepts the configured admin credentials', () {
      expect(DemoAuth.isAdmin('admin@foundu.ac.id', 'admin123'), isTrue);
    });

    test('rejects a wrong password and other admin-like email addresses', () {
      expect(DemoAuth.isAdmin('admin@foundu.ac.id', 'wrongpass'), isFalse);
      expect(DemoAuth.isAdmin('foundu@admin.ac.id', 'wrongpass'), isFalse);
      expect(DemoAuth.isAdmin('foundu@admin.ac.id', 'admin123'), isFalse);
      expect(DemoAuth.isAdmin('admin1@mhs.unsoed.ac.id', 'admin123'), isFalse);
    });

    test('normalizes admin email whitespace and casing', () {
      expect(DemoAuth.isAdmin('  ADMIN@FOUNDU.AC.ID ', 'admin123'), isTrue);
    });
  });
}
