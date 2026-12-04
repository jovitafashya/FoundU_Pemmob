class PickupPoint {
  const PickupPoint({required this.name, required this.address});

  final String name;
  final String address;

  Map<String, String> toMap() => {'name': name, 'address': address};

  factory PickupPoint.fromValue(dynamic value) {
    if (value is Map) {
      return PickupPoint(
        name: value['name'] as String? ?? 'Titik pengambilan',
        address: value['address'] as String? ?? '',
      );
    }
    final name = value as String;
    final address = switch (name) {
      'Pos Gerbang Utama' => 'Gerbang Utama Kampus',
      'Pos Fakultas A' => 'Lobby Fakultas A',
      'Pos Perpustakaan' => 'Lantai 1 Perpustakaan Pusat',
      'Gedung B' => 'Dekat tangga Gedung B',
      _ => 'Area kampus UNSOED',
    };
    return PickupPoint(name: name, address: address);
  }
}
