import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:foundu/app/controllers/foundu_controller.dart';
import 'package:foundu/app/models/found_item.dart';
import 'package:foundu/app/models/pickup_point.dart';
import 'package:foundu/app/routes/app_pages.dart';
import 'package:foundu/app/routes/app_routes.dart';
import 'package:foundu/app/views/admin_view.dart';
import 'package:foundu/app/views/detail_view.dart';
import 'package:foundu/app/views/home_view.dart';
import 'package:foundu/app/views/login_view.dart';
import 'package:foundu/app/views/profile_view.dart';
import 'package:foundu/app/views/register_view.dart';
import 'package:foundu/app/views/report_view.dart';
import 'package:foundu/main.dart';

class _ViewController extends FoundUController {
  // The tests intentionally avoid disk initialization from the production controller.
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _RoutingController extends _ViewController {
  bool? lastLoginWasAdmin;

  @override
  Future<void> signIn(
    String email, {
    required bool admin,
    String? name,
  }) async {
    lastLoginWasAdmin = admin;
    controllerAuthenticated();
    await Get.offAllNamed<void>(admin ? AppRoutes.admin : AppRoutes.home);
  }

  void controllerAuthenticated() {
    isAuthenticated.value = true;
    isAdmin.value = lastLoginWasAdmin ?? false;
  }
}

_ViewController _populatedController() {
  final controller = _ViewController();
  controller.items.addAll([
    FoundItem(
      id: 'item-1',
      name: 'Dompet kulit hitam panjang',
      description: 'Dompet ditemukan di area kampus.',
      category: 'Aksesori',
      location: 'Kantin Fakultas Teknik',
      pickupPoint: 'Pos Gerbang Utama',
      reporter: 'Mahasiswa UNSOED',
      whatsapp: '081234567890',
      reporterEmail: 'pelapor@mhs.unsoed.ac.id',
      foundAt: DateTime(2026, 12, 4),
    ),
    FoundItem(
      id: 'item-2',
      name: 'Kartu mahasiswa',
      description: 'Kartu ditemukan dekat perpustakaan.',
      category: 'Dokumen',
      location: 'Perpustakaan Pusat',
      pickupPoint: 'Pos Perpustakaan',
      reporter: 'Mahasiswa UNSOED',
      whatsapp: '081234567890',
      reporterEmail: 'pelapor@mhs.unsoed.ac.id',
      foundAt: DateTime(2026, 12, 3),
    ),
  ]);
  controller.categories.addAll(['Aksesori', 'Dokumen']);
  controller.locations.addAll([
    const PickupPoint(name: 'Pos Gerbang Utama', address: 'Gerbang utama'),
    const PickupPoint(name: 'Pos Perpustakaan', address: 'Gedung pusat'),
  ]);
  controller.reports.add({
    'id': 'report-1',
    'itemId': 'item-1',
    'name': 'Dompet kulit hitam panjang',
    'reason': 'Informasi lokasi perlu diperiksa oleh admin.',
    'admin': 'Admin FoundU',
    'date': DateTime(2026, 12, 4).toIso8601String(),
    'status': 'Menunggu',
  });
  return controller;
}

void main() {
  test('category pickers put Perhiasan last and Lainnya before it', () {
    final controller = _ViewController();
    controller.categories.addAll([
      'Perhiasan',
      'Elektronik',
      'Lainnya',
      'Aksesori',
    ]);

    expect(controller.orderedCategories, [
      'Elektronik',
      'Aksesori',
      'Lainnya',
      'Perhiasan',
    ]);
  });

  tearDown(() => Get.reset());

  Future<void> pumpAdminAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = _populatedController();
    Get.put<FoundUController>(controller);
    await tester.pumpWidget(const GetMaterialApp(home: AdminView()));
    await tester.pumpAndSettle();
  }

  testWidgets('admin dashboard fits a phone without runtime errors', (
    tester,
  ) async {
    await pumpAdminAt(tester, const Size(440, 956));

    expect(find.text('Ringkasan'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin navigation fits a narrow phone without overflow', (
    tester,
  ) async {
    await pumpAdminAt(tester, const Size(320, 640));

    expect(find.text('Ringkasan'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin dashboard fits a desktop without runtime errors', (
    tester,
  ) async {
    await pumpAdminAt(tester, const Size(1366, 900));

    expect(find.text('PENGELOLAAN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('student home builds without runtime errors', (tester) async {
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.put<FoundUController>(_populatedController());

    await tester.pumpWidget(const GetMaterialApp(home: HomeView()));
    await tester.pumpAndSettle();

    expect(find.text('Barang tersedia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('app opens public listings and asks login to report', (
    tester,
  ) async {
    final controller = _populatedController();
    Get.put<FoundUController>(controller);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Barang tersedia'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsNothing);
    await tester.tap(find.text('Laporkan barang'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login and registration forms fit a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GetMaterialApp(home: LoginView()));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.text('Ingat saya'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Silahkan hubungi administrator kampus melalui email foundu@admin.ac.id',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const GetMaterialApp(home: RegisterView()));
    await tester.pumpAndSettle();
    expect(find.text('Buat Akun Baru'), findsOneWidget);
    expect(find.text('Nomor WhatsApp'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fixed admin credentials open the admin dashboard', (
    tester,
  ) async {
    final controller = _RoutingController();
    Get.put<FoundUController>(controller);
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.login,
        getPages: AppPages.pages,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'foundu@admin.ac.id',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'admin123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(controller.lastLoginWasAdmin, isTrue);
    expect(find.text('Ringkasan'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile and report forms fit a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.put<FoundUController>(_populatedController());

    await tester.pumpWidget(const GetMaterialApp(home: ProfileView()));
    await tester.pumpAndSettle();
    expect(find.text('Informasi akun'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const GetMaterialApp(home: ReportView()));
    await tester.pumpAndSettle();
    expect(find.text('Laporkan Barang Temuan'), findsOneWidget);
    final pickupDropdown = find.byType(DropdownButtonFormField<String>).at(1);
    await tester.ensureVisible(pickupDropdown);
    await tester.pumpAndSettle();
    await tester.tap(pickupDropdown);
    await tester.pumpAndSettle();
    expect(find.text('Gedung A Fakultas Teknik'), findsOneWidget);
    expect(find.text('UPT Unsoed'), findsOneWidget);
    expect(find.text('Gedung B Feb'), findsOneWidget);
    await tester.tap(find.text('Lainnya').last);
    await tester.pumpAndSettle();
    expect(find.text('Titik pengambilan lainnya'), findsOneWidget);
    expect(find.text('Ketik lokasi pengambilan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('item detail fits a phone without layout errors', (tester) async {
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = _populatedController();
    controller.isAuthenticated.value = true;
    controller.userEmail.value = 'aku@mhs.unsoed.ac.id';
    Get.put<FoundUController>(controller);

    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(),
        getPages: [
          GetPage(name: '/detail', page: () => const DetailView()),
        ],
      ),
    );
    Get.toNamed('/detail', arguments: controller.items.first);
    await tester.pumpAndSettle();

    expect(find.text('Detail barang'), findsOneWidget);
    expect(find.text('Informasi barang'), findsOneWidget);
    expect(find.text('Email kampus pelapor'), findsOneWidget);
    expect(find.text('pelapor@mhs.unsoed.ac.id'), findsOneWidget);
    expect(find.text('Hubungi pelapor lewat email kampus.'), findsOneWidget);
    expect(find.text('Mahasiswa UNSOED'), findsNothing);
    expect(find.text('081234567890'), findsNothing);
    expect(find.text('Laporkan informasi yang tidak sesuai'), findsNothing);
    expect(
      find.text('Klaim hanya dapat dilakukan oleh akun pelapor barang ini.'),
      findsOneWidget,
    );
    expect(find.text('Tandai barang sudah diambil'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('item detail header fits a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = _populatedController();
    Get.put<FoundUController>(controller);

    await tester.pumpWidget(
      GetMaterialApp(
        home: const Scaffold(),
        getPages: [
          GetPage(name: '/detail', page: () => const DetailView()),
        ],
      ),
    );
    Get.toNamed('/detail', arguments: controller.items.first);
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
