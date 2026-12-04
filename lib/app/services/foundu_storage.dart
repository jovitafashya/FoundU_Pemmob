import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/found_item.dart';
import '../models/pickup_point.dart';

/// Satu tempat untuk semua operasi baca/tulis Hive pada aplikasi.
class FoundUStorage {
  static late Box<Map> _items;
  static late Box<dynamic> _settings;
  static late Box<Map> _reports;
  static late Box<dynamic> _profile;

  /// Membuka box Hive dan menyiapkan data awal untuk demo.
  static Future<void> init() async {
    _items = await Hive.openBox<Map>('found_items');
    _settings = await Hive.openBox<dynamic>('foundu_settings');
    _reports = await Hive.openBox<Map>('foundu_reports');
    _profile = await Hive.openBox<dynamic>('foundu_profile');
    if (_settings.get('demo_seeded') != true) {
      final samplePinPhoto = await _loadSamplePinPhoto();
      if (_items.isEmpty) {
        await _seedItems(samplePinPhoto);
      } else if (!_items.containsKey('seed-pin')) {
        await _items.put('seed-pin', _samplePin(samplePinPhoto).toMap());
      }
      await _settings.put('demo_seeded', true);
    } else if (!_items.containsKey('seed-pin')) {
      await _items.put(
        'seed-pin',
        _samplePin(await _loadSamplePinPhoto()).toMap(),
      );
    }
    for (final key in _items.keys.toList()) {
      final record = _items.get(key);
      if (record == null || record['reporterEmail'] != null) continue;
      final migrated = Map<dynamic, dynamic>.from(record);
      migrated['reporterEmail'] = switch (migrated['id']) {
        'seed-pin' => 'qayla@mhs.unsoed.ac.id',
        'seed-wallet' => 'admin@foundu.ac.id',
        _ => '',
      };
      await _items.put(key, migrated);
    }
    if (_settings.get('categories') == null) {
      await _settings.put('categories', [
        'Elektronik',
        'Dokumen',
        'Aksesori',
        'Lainnya',
        'Perhiasan',
      ]);
    }
    if (_settings.get('locations') == null) {
      await saveLocations(const [
        PickupPoint(name: 'Pos Gerbang Utama', address: 'Gerbang Utama Kampus'),
        PickupPoint(name: 'Pos Fakultas A', address: 'Lobby Fakultas A'),
        PickupPoint(
          name: 'Pos Perpustakaan',
          address: 'Lantai 1 Perpustakaan Pusat',
        ),
        PickupPoint(name: 'Gedung B', address: 'Dekat tangga Gedung B'),
      ]);
    } else {
      final savedLocations = _settings.get('locations')!;
      if (savedLocations.isNotEmpty && savedLocations.first is String) {
        await saveLocations(
          savedLocations.map((value) => PickupPoint.fromValue(value)).toList(),
        );
      }
    }
  }

  /// Membaca barang dari Hive dan mengurutkannya dari yang terbaru.
  static List<FoundItem> get items =>
      _items.values.map((value) => FoundItem.fromMap(value)).toList()
        ..sort((a, b) => b.foundAt.compareTo(a.foundAt));

  static List<String> get categories =>
      (_settings.get('categories') ?? <dynamic>[]).cast<String>();

  static List<PickupPoint> get locations =>
      (_settings.get('locations') ?? <dynamic>[])
          .map<PickupPoint>((value) => PickupPoint.fromValue(value))
          .toList();

  /// Menyimpan atau memperbarui barang menggunakan ID sebagai kunci.
  static Future<void> saveItem(FoundItem item) =>
      _items.put(item.id, item.toMap());
  static Future<void> deleteItem(String id) => _items.delete(id);

  static Future<void> saveCategories(List<String> values) =>
      _settings.put('categories', values);
  static Future<void> saveLocations(List<PickupPoint> values) =>
      _settings.put('locations', values.map((point) => point.toMap()).toList());

  static List<Map> get reports => _reports.values.toList();
  static Future<void> saveReport(String id, Map report) =>
      _reports.put(id, report);

  static Future<void> updateReport(String id, Map report) =>
      _reports.put(id, report);
  static Future<void> deleteReport(String id) => _reports.delete(id);

  static Future<void> saveProfile(
    String name,
    String email,
    String phone,
  ) async {
    await _profile.putAll({'name': name, 'email': email, 'phone': phone});
  }

  static String get profileName =>
      _profile.get('name', defaultValue: 'Mahasiswa UNSOED') as String;
  static String get profileEmail =>
      _profile.get('email', defaultValue: '') as String;
  static String get profilePhone =>
      _profile.get('phone', defaultValue: '') as String;

  static Future<Uint8List> _loadSamplePinPhoto() async {
    final image = await rootBundle.load('assets/images/sample_pin.jpg');
    return image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes);
  }

  static FoundItem _samplePin(Uint8List photoBytes) => FoundItem(
    id: 'seed-pin',
    name: 'Pin',
    description: 'Tulisan PSDM.',
    category: 'Aksesori',
    location: 'Kantin',
    pickupPoint: 'Pos Perpustakaan',
    pickupAddress: 'Lantai 1 Perpustakaan Pusat',
    reporter: 'Qayla',
    whatsapp: '089876859654',
    reporterEmail: 'qayla@mhs.unsoed.ac.id',
    foundAt: DateTime.now().subtract(const Duration(days: 1)),
    photoBytes: photoBytes,
  );

  static Future<void> _seedItems(Uint8List pinPhoto) async {
    final now = DateTime.now();
    final sample = [
      FoundItem(
        id: 'seed-wallet',
        name: 'dompet',
        description: 'Dompet warna gelap ditemukan di area kampus.',
        category: 'Lainnya',
        location: 'Area kampus',
        pickupPoint: 'Pos Gerbang Utama',
        pickupAddress: 'Gerbang Utama Kampus',
        reporter: 'Administrator',
        whatsapp: 'Belum ditambahkan',
        reporterEmail: 'admin@foundu.ac.id',
        foundAt: now.subtract(const Duration(days: 1)),
      ),
      _samplePin(pinPhoto),
    ];
    for (final item in sample) {
      await _items.put(item.id, item.toMap());
    }
  }
}
