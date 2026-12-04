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

  Future<void> deleteItem(String id) async {
    await FoundUStorage.deleteItem(id);
    refreshData();
  }

  Future<void> reportItem(FoundItem item, String reason) async {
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
    await FoundUStorage.saveProfile(userName.value, email, userPhone.value);
    Get.offAllNamed(admin ? AppRoutes.admin : AppRoutes.home);
  }

  void logout() {
    isAdmin.value = false;
    Get.offAllNamed(AppRoutes.login);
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
