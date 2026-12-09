// Model kecil untuk menyimpan nama lokasi dan alamat pengambilannya.
class PickupPoint {
  const PickupPoint({
    required this.name,
    required this.address,
  }); // Setelah dibuat, nilai titik ini tidak diubah langsung.

  final String name; // Nama lokasi yang dipilih pengguna.
  final String address; // Detail supaya lokasi lebih mudah ditemukan.

  Map<String, String> toMap() => {
    // Ubah objek ini ke Map sebelum disimpan di Hive.
    'name': name, // Simpan nama lokasinya.
    'address': address, // Simpan petunjuk alamatnya.
  };

  factory PickupPoint.fromValue(dynamic value) {
    // Data lama berbentuk String, sedangkan data baru berbentuk Map.
    if (value is Map) {
      return PickupPoint(
        name:
            value['name'] as String? ??
            'Titik pengambilan', // Kalau nama kosong, pakai nama umum ini.
        address: value['address'] as String? ?? '', // Alamat boleh belum diisi.
      );
    }
    final name =
        value as String; // Versi lama memang cuma menyimpan nama lokasi.
    final address = switch (name) {
      // Cocokkan nama lama dengan alamat yang sesuai.
      'Pos Gerbang Utama' =>
        'Gerbang Utama Kampus', // Petunjuk untuk pos gerbang utama.
      'Pos Fakultas A' => 'Lobby Fakultas A', // Petunjuk untuk pos Fakultas A.
      'Pos Perpustakaan' =>
        'Lantai 1 Perpustakaan Pusat', // Petunjuk untuk pos perpustakaan.
      'Gedung B' => 'Dekat tangga Gedung B', // Petunjuk untuk Gedung B.
      _ => 'Area kampus UNSOED', // Lokasi lain pakai petunjuk umum ini.
    };
    return PickupPoint(
      name: name,
      address: address,
    ); // Hasil konversi dikembalikan sebagai objek PickupPoint.
  }
}
