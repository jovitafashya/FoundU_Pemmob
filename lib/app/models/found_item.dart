import 'dart:typed_data';

class FoundItem {
  const FoundItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.location,
    required this.pickupPoint,
    this.pickupAddress = '',
    required this.reporter,
    required this.whatsapp,
    this.reporterEmail = '',
    required this.foundAt,
    this.photoBytes,
    this.status = 'Tersedia',
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String location;
  final String pickupPoint;
  final String pickupAddress;
  final String reporter;
  final String whatsapp;
  final String reporterEmail;
  final DateTime foundAt;
  final Uint8List? photoBytes;
  final String status;

  /// Membuat salinan barang dengan beberapa nilai yang diperbarui.
  FoundItem copyWith({
    String? name,
    String? description,
    String? category,
    String? location,
    String? pickupPoint,
    String? pickupAddress,
    String? reporter,
    String? whatsapp,
    String? reporterEmail,
    DateTime? foundAt,
    Uint8List? photoBytes,
    String? status,
  }) => FoundItem(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    location: location ?? this.location,
    pickupPoint: pickupPoint ?? this.pickupPoint,
    pickupAddress: pickupAddress ?? this.pickupAddress,
    reporter: reporter ?? this.reporter,
    whatsapp: whatsapp ?? this.whatsapp,
    reporterEmail: reporterEmail ?? this.reporterEmail,
    foundAt: foundAt ?? this.foundAt,
    photoBytes: photoBytes ?? this.photoBytes,
    status: status ?? this.status,
  );

  /// Mengubah model menjadi Map agar dapat disimpan sebagai record Hive.
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'location': location,
    'pickupPoint': pickupPoint,
    'pickupAddress': pickupAddress,
    'reporter': reporter,
    'whatsapp': whatsapp,
    'reporterEmail': reporterEmail,
    'foundAt': foundAt.toIso8601String(),
    'photoBytes': photoBytes,
    'status': status,
  };

  /// Membaca record Hive dan membentuk model barang kembali.
  factory FoundItem.fromMap(Map<dynamic, dynamic> map) {
    final photo = map['photoBytes'];
    return FoundItem(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      location: map['location'] as String,
      pickupPoint: map['pickupPoint'] as String,
      pickupAddress: map['pickupAddress'] as String? ?? '',
      reporter: map['reporter'] as String,
      whatsapp: map['whatsapp'] as String,
      reporterEmail: map['reporterEmail'] as String? ?? '',
      foundAt: DateTime.parse(map['foundAt'] as String),
      photoBytes: photo is Uint8List
          ? photo
          : photo is List<int>
          ? Uint8List.fromList(photo)
          : null,
      status: map['status'] as String? ?? 'Tersedia',
    );
  }
}
