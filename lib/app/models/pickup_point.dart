// Model nama titik pengambilan dan alamat rinci barang.
class PickupPoint {
  const PickupPoint({
    required this.name,
    required this.address,
  }); // Buat titik pengambilan yang tidak berubah.

  final String name; // Nama singkat lokasi pengambilan.
  final String address; // Petunjuk alamat yang lebih detail.

  Map<String, String> toMap() => {
    // Ubah titik menjadi Map untuk disimpan di Hive.
    'name': name, // Simpan nama titik.
    'address': address, // Simpan alamat titik.
  };

  factory PickupPoint.fromValue(dynamic value) {
    // Baca format Map baru atau String dari data versi lama.
    if (value is Map) {
      return PickupPoint(
        name:
            value['name'] as String? ??
            'Titik pengambilan', // Gunakan nama cadangan jika data kosong.
        address: value['address'] as String? ?? '', // Alamat bersifat opsional.
      );
    }
    final name = value as String; // Format lama hanya menyimpan nama lokasi.
    final address = switch (name) {
      // Tambahkan alamat yang dikenal untuk lokasi bawaan lama.
      'Pos Gerbang Utama' =>
        'Gerbang Utama Kampus', // Alamat bawaan pos gerbang.
      'Pos Fakultas A' => 'Lobby Fakultas A', // Alamat bawaan pos fakultas.
      'Pos Perpustakaan' =>
        'Lantai 1 Perpustakaan Pusat', // Alamat bawaan perpustakaan.
      'Gedung B' => 'Dekat tangga Gedung B', // Alamat bawaan Gedung B.
      _ => 'Area kampus UNSOED', // Alamat umum untuk lokasi tambahan.
    };
    return PickupPoint(
      name: name,
      address: address,
    ); // Kembalikan titik hasil konversi.
  }
}
