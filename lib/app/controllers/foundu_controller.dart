import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/found_item.dart';
import '../models/pickup_point.dart';
import '../services/foundu_storage.dart';
import '../routes/app_routes.dart';

class FoundUController extends GetxController {
  // Data reaktif: perubahan di sini otomatis memperbarui widget Obx.
  final items = <FoundItem>[].obs;
  final categories = <String>[].obs;
  final locations = <PickupPoint>[].obs;
  final reports = <Map>[].obs;
  final query = ''.obs;
  final selectedCategory = 'Semua kategori'.obs;
  final selectedStatus = 'Semua status'.obs;
  final userName = 'Mahasiswa UNSOED'.obs;
  final userEmail = ''.obs;
  final userPhone = ''.obs;
  final isAdmin = false.obs;
  final isAuthenticated = false.obs;
  String? _pendingAuthenticatedRoute;
  Object? _pendingRouteArguments;
  bool _returnToPreviousRouteAfterSignIn = false;

  @override
  void onInit() {
    super.onInit();
    refreshData();
  }

  /// Membaca ulang data Hive setelah operasi tambah, edit, atau hapus.
  void refreshData() {
    items.assignAll(FoundUStorage.items);
    categories.assignAll(FoundUStorage.categories);
    locations.assignAll(FoundUStorage.locations);
    reports.assignAll(FoundUStorage.reports);
    if (userEmail.value.isEmpty) {
      userName.value = FoundUStorage.profileName;
      userEmail.value = FoundUStorage.profileEmail;
      userPhone.value = FoundUStorage.profilePhone;
    }
  }

  /// Daftar yang ditampilkan setelah pencarian dan dua filter diterapkan.
  List<FoundItem> get filteredItems => items.where((item) {
    final matchesQuery =
        query.value.isEmpty ||
        '${item.name} ${item.description} ${item.location}'
            .toLowerCase()
            .contains(query.value.toLowerCase());
    final matchesCategory =
        selectedCategory.value == 'Semua kategori' ||
        item.category == selectedCategory.value;
    final matchesStatus =
        selectedStatus.value == 'Semua status' ||
        item.status == selectedStatus.value;
    return matchesQuery && matchesCategory && matchesStatus;
  }).toList();

  /// Keep the catch-all option before Perhiasan in category pickers.
  List<String> get orderedCategories {
    final values = categories.toList();
    final jewelry = values
        .where((value) => value.trim().toLowerCase() == 'perhiasan')
        .toList();
    final other = values
        .where((value) => value.trim().toLowerCase() == 'lainnya')
        .toList();
    final regular = values
        .where(
          (value) =>
              value.trim().toLowerCase() != 'lainnya' &&
              value.trim().toLowerCase() != 'perhiasan',
        )
        .toList();
    return [...regular, ...other, ...jewelry];
  }

  int get availableCount =>
      items.where((item) => item.status == 'Tersedia').length;
  int get claimedCount =>
      items.where((item) => item.status == 'Terklaim').length;
  int get verifiedCount =>
      items.where((item) => item.status == 'Diverifikasi').length;
  int get pendingReportCount =>
      reports.where((report) => report['status'] != 'Dihapus').length;

  Future<void> addItem({
    required String name,
    required String description,
    required String category,
    required String location,
    required String pickupPoint,
    String pickupAddress = '',
    Uint8List? photoBytes,
  }) async {
    if (!isAuthenticated.value) {
      requireAuthentication(route: AppRoutes.report);
      return;
    }
    final item = FoundItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      description: description.trim(),
      category: category,
      location: location,
      pickupPoint: pickupPoint,
      pickupAddress: pickupAddress,
      reporter: userName.value,
      whatsapp: userPhone.value.isEmpty ? 'Belum ditambahkan' : userPhone.value,
      reporterEmail: userEmail.value,
      foundAt: DateTime.now(),
      photoBytes: photoBytes,
    );
    await FoundUStorage.saveItem(item);
    refreshData();
  }

  /// Memperbarui status barang dari panel admin atau aksi klaim mahasiswa.
  Future<void> updateStatus(FoundItem item, String status) async {
    await FoundUStorage.saveItem(item.copyWith(status: status));
    refreshData();
  }

  /// Hanya akun pelapor yang boleh menandai barangnya telah diambil.
  Future<bool> claimItem(FoundItem item) async {
    if (!isAuthenticated.value) {
      requireAuthentication();
      return false;
    }
    final isReporter =
        !isAdmin.value &&
        item.reporterEmail.isNotEmpty &&
        userEmail.value.trim().toLowerCase() ==
            item.reporterEmail.trim().toLowerCase();
    if (!isReporter || item.status == 'Terklaim') {
      showMessage('Klaim hanya dapat dilakukan oleh akun pelapor barang ini.');
      return false;
    }
    await updateStatus(item, 'Terklaim');
    return true;
  }

  Future<void> deleteItem(String id) async {
    await FoundUStorage.deleteItem(id);
    refreshData();
  }

  Future<void> reportItem(FoundItem item, String reason) async {
    if (!isAuthenticated.value) {
      requireAuthentication();
      return;
    }
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await FoundUStorage.saveReport(id, {
      'id': id,
      'itemId': item.id,
      'name': item.name,
      'reason': reason,
      'admin': 'Admin FoundU',
      'date': DateTime.now().toIso8601String(),
    });
    refreshData();
  }

  Future<void> moderateReport(Map report) async {
    await FoundUStorage.deleteItem(report['itemId'] as String);
    final handled = Map<String, dynamic>.from(report);
    handled['status'] = 'Dihapus';
    handled['admin'] = 'Admin FoundU';
    handled['date'] = DateTime.now().toIso8601String();
    await FoundUStorage.updateReport(report['id'] as String, handled);
    refreshData();
  }

  Future<void> saveProfile(String name, String email, String phone) async {
    if (!isAuthenticated.value) {
      requireAuthentication(route: AppRoutes.profile);
      return;
    }
    userName.value = name.trim();
    userEmail.value = email.trim();
    userPhone.value = phone.trim();
    await FoundUStorage.saveProfile(name.trim(), email.trim(), phone.trim());
  }

  Future<void> addSetting({
    required bool category,
    required String value,
    String address = '',
  }) async {
    if (value.trim().isEmpty) return;
    if (category) {
      categories.add(value.trim());
      await FoundUStorage.saveCategories(categories.toList());
    } else {
      locations.add(PickupPoint(name: value.trim(), address: address.trim()));
      await FoundUStorage.saveLocations(locations.toList());
    }
  }

  Future<void> editSetting({
    required bool category,
    required int index,
    required String value,
    String? address,
  }) async {
    if (category) {
      final old = categories[index];
      categories[index] = value.trim();
      await _renameCategoryOnItems(old, value.trim());
      await FoundUStorage.saveCategories(categories.toList());
    } else {
      final old = locations[index];
      final updatedAddress = address?.trim() ?? old.address;
      locations[index] = PickupPoint(
        name: value.trim(),
        address: updatedAddress,
      );
      await _renamePickupPointOnItems(old.name, value.trim(), updatedAddress);
      await FoundUStorage.saveLocations(locations.toList());
    }
    refreshData();
  }

  Future<void> _renameCategoryOnItems(String oldName, String newName) async {
    final affectedItems = items.where((item) => item.category == oldName);
    for (final item in affectedItems) {
      await FoundUStorage.saveItem(item.copyWith(category: newName));
    }
  }

  Future<void> _renamePickupPointOnItems(
    String oldName,
    String newName,
    String address,
  ) async {
    final affectedItems = items.where((item) => item.pickupPoint == oldName);
    for (final item in affectedItems) {
      await FoundUStorage.saveItem(
        item.copyWith(pickupPoint: newName, pickupAddress: address),
      );
    }
  }

  Future<bool> deleteSetting({
    required bool category,
    required int index,
  }) async {
    final inUse = category
        ? items.any((item) => item.category == categories[index])
        : items.any((item) => item.pickupPoint == locations[index].name);
    if (inUse) return false;
    if (category) {
      categories.removeAt(index);
      await FoundUStorage.saveCategories(categories.toList());
    } else {
      locations.removeAt(index);
      await FoundUStorage.saveLocations(locations.toList());
    }
    return true;
  }

  Future<void> signIn(String email, {required bool admin, String? name}) async {
    final parts = email.split('@');
    userName.value = name?.trim().isNotEmpty == true
        ? name!.trim()
        : parts.first
              .replaceAll(RegExp(r'[._-]+'), ' ')
              .split(' ')
              .map(
                (part) => part.isEmpty
                    ? part
                    : '${part[0].toUpperCase()}${part.substring(1)}',
              )
              .join(' ');
    userEmail.value = email;
    isAdmin.value = admin;
    isAuthenticated.value = true;
    await FoundUStorage.saveProfile(userName.value, email, userPhone.value);
    if (admin) {
      _clearPendingRoute();
      Get.offAllNamed(AppRoutes.admin);
    } else if (_pendingAuthenticatedRoute != null) {
      final route = _pendingAuthenticatedRoute!;
      final arguments = _pendingRouteArguments;
      _clearPendingRoute();
      Get.offNamed(route, arguments: arguments);
    } else if (_returnToPreviousRouteAfterSignIn) {
      _clearPendingRoute();
      Get.back();
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  /// Buka fitur mahasiswa setelah login, sambil menyimpan tujuan awalnya.
  void requireAuthentication({String? route, Object? arguments}) {
    if (isAuthenticated.value) {
      if (route != null) Get.toNamed(route, arguments: arguments);
      return;
    }
    _pendingAuthenticatedRoute = route;
    _pendingRouteArguments = arguments;
    _returnToPreviousRouteAfterSignIn = route == null;
    Get.toNamed(AppRoutes.login);
  }

  void _clearPendingRoute() {
    _pendingAuthenticatedRoute = null;
    _pendingRouteArguments = null;
    _returnToPreviousRouteAfterSignIn = false;
  }

  void logout() {
    isAdmin.value = false;
    isAuthenticated.value = false;
    _clearPendingRoute();
    Get.offAllNamed(AppRoutes.home);
  }

  void setSearch(String value) => query.value = value;
  void resetFilters() {
    query.value = '';
    selectedCategory.value = 'Semua kategori';
    selectedStatus.value = 'Semua status';
  }

  void showMessage(String message) => Get.snackbar(
    'FoundU',
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: const Color(0xFF292442),
    colorText: Colors.white,
    margin: const EdgeInsets.all(16),
  );
}
