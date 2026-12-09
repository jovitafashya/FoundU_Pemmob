import 'dart:typed_data'; // Dipakai buat menyimpan foto barang sebagai kumpulan byte.

// Satu objek FoundItem mewakili barang yang dilaporkan mahasiswa.
class FoundItem {
  const FoundItem({
    required this.id, // ID ini dipakai buat membedakan barang satu dengan lainnya.
    required this.name, // Nama barang yang dilihat pengguna.
    required this.description, // Penjelasan ciri-ciri barang.
    required this.category, // Kategori untuk mengelompokkan barang.
    required this.location, // Lokasi tempat barang ditemukan.
    required this.pickupPoint, // Lokasi yang dipakai untuk mengambil barang.
    this.pickupAddress = '', // Detail alamat tambahan, boleh dikosongkan.
    required this.reporter, // Nama orang yang melaporkan barang.
    required this.whatsapp, // Kolom kontak lama yang masih dipakai data tersimpan.
    this.reporterEmail = '', // Email pelapor untuk dihubungi.
    required this.foundAt, // Waktu barang ditemukan.
    this.photoBytes, // Foto disimpan sebagai byte; nilainya boleh kosong.
    this.status = 'Tersedia', // Kalau belum diatur, status awalnya Tersedia.
  });

  final String id; // Identitas unik yang dipakai saat menyimpan record.
  final String name; // Nama yang tampil di kartu barang dan halaman detail.
  final String description; // Keterangan lengkap barang di halaman detail.
  final String category; // Kategori barang, misalnya Aksesori.
  final String location; // Tempat barang ditemukan.
  final String pickupPoint; // Nama titik pengambilan barang.
  final String pickupAddress; // Petunjuk alamat yang lebih rinci.
  final String reporter; // Nama mahasiswa yang mengirim laporan barang.
  final String
  whatsapp; // Data kontak lama agar record sebelumnya tetap terbaca.
  final String reporterEmail; // Email kampus untuk menghubungi pelapor.
  final DateTime foundAt; // Tanggal dan jam barang ditemukan.
  final Uint8List? photoBytes; // Isi foto; null kalau barang tidak punya foto.
  final String status; // Status barang, contohnya Tersedia atau Terklaim.

  /// Bikin salinan barang kalau ada data yang perlu diubah.
  FoundItem copyWith({
    // Parameter yang tidak diisi akan tetap memakai nilai dari barang lama.
    String? name, // Nama baru jika barang diedit.
    String? description, // Deskripsi baru jika barang diedit.
    String? category, // Kategori baru jika barang dipindahkan kategori.
    String? location, // Lokasi temuan baru.
    String? pickupPoint, // Titik pengambilan baru.
    String? pickupAddress, // Alamat rinci yang baru.
    String? reporter, // Nama pelapor baru.
    String? whatsapp, // Nilai kontak untuk menjaga data lama.
    String? reporterEmail, // Email kampus pelapor yang baru.
    DateTime? foundAt, // Waktu temuan baru.
    Uint8List? photoBytes, // Foto baru dalam bentuk byte.
    String? status, // Status baru, misalnya Terklaim.
  }) => FoundItem(
    id: id, // ID tetap sama karena ini masih barang yang sama.
    name: name ?? this.name, // Ganti nama kalau ada nilai baru.
    description:
        description ??
        this.description, // Kalau tidak ada deskripsi baru, pakai yang lama.
    category:
        category ??
        this.category, // Kalau kategori tidak diganti, pertahankan yang lama.
    location:
        location ??
        this.location, // Lokasi tetap sama kalau tidak ada perubahan.
    pickupPoint:
        pickupPoint ??
        this.pickupPoint, // Pakai titik baru kalau memang diganti.
    pickupAddress:
        pickupAddress ??
        this.pickupAddress, // Alamat lama tetap dipakai kalau tidak diganti.
    reporter:
        reporter ??
        this.reporter, // Nama pelapor tetap sama kalau tidak diedit.
    whatsapp: whatsapp ?? this.whatsapp, // Pertahankan data kontak lama kalau tidak ada nilai baru.
    reporterEmail:
        reporterEmail ??
        this.reporterEmail, // Email lama tetap dipakai kalau tidak diganti.
    foundAt:
        foundAt ?? this.foundAt, // Waktu lama tetap dipakai kalau tidak diubah.
    photoBytes:
        photoBytes ??
        this.photoBytes, // Foto lama tetap dipakai kalau tidak diganti.
    status:
        status ??
        this.status, // Bagian ini biasanya dipakai saat status berubah.
  );

  /// Mengubah objek barang ke Map supaya bisa disimpan oleh Hive.
  Map<String, dynamic> toMap() => {
    // Setiap key di bawah ini jadi nama kolom saat data ditaruh di Hive.
    'id': id, // Simpan ID barang.
    'name': name, // Simpan nama barang.
    'description': description, // Simpan deskripsi dan ciri barang.
    'category': category, // Simpan kategori barang.
    'location': location, // Simpan lokasi barang ditemukan.
    'pickupPoint': pickupPoint, // Simpan titik untuk mengambil barang.
    'pickupAddress': pickupAddress, // Simpan detail alamat pengambilan.
    'reporter': reporter, // Simpan nama pelapor.
    'whatsapp':
        whatsapp, // Simpan kolom kontak lama supaya data lama tetap cocok.
    'reporterEmail': reporterEmail, // Simpan email kampus pelapor.
    'foundAt': foundAt
        .toIso8601String(), // Ubah tanggal jadi teks supaya gampang disimpan.
    'photoBytes': photoBytes, // Simpan byte foto kalau ada.
    'status': status, // Simpan status barang saat ini.
  };

  /// Membaca Map dari Hive lalu mengubahnya lagi jadi objek barang.
  factory FoundItem.fromMap(Map<dynamic, dynamic> map) {
    // Dengan cara ini, data yang tersimpan bisa dipakai lagi oleh halaman aplikasi.
    final photo =
        map['photoBytes']; // Ambil foto karena formatnya mungkin perlu diubah.
    return FoundItem(
      id: map['id'] as String, // Ambil ID yang tadi disimpan.
      name: map['name'] as String, // Ambil nama barang.
      description: map['description'] as String, // Ambil ciri-ciri barang.
      category: map['category'] as String, // Ambil kategori barang.
      location: map['location'] as String, // Ambil lokasi barang ditemukan.
      pickupPoint:
          map['pickupPoint'] as String, // Ambil titik pengambilan barang.
      pickupAddress:
          map['pickupAddress'] as String? ??
          '', // Data lama yang belum punya alamat detail tetap bisa dibaca.
      reporter: map['reporter'] as String, // Ambil nama orang yang melapor.
      whatsapp: map['whatsapp'] as String, // Ambil nilai kontak lama dari data.
      reporterEmail:
          map['reporterEmail'] as String? ??
          '', // Kalau data lama belum punya email, isi dengan teks kosong.
      foundAt: DateTime.parse(
        map['foundAt'] as String,
      ), // Ubah teks tanggal yang disimpan menjadi DateTime lagi.
      photoBytes: photo is Uint8List
          ? photo // Kalau sudah berbentuk byte, langsung pakai.
          : photo is List<int>
          ? Uint8List.fromList(
              photo,
            ) // Ubah format list lama menjadi byte foto.
          : null, // Kalau formatnya tidak dikenal, anggap foto tidak ada.
      status:
          map['status'] as String? ??
          'Tersedia', // Data lama tanpa status dianggap masih tersedia.
    );
  }
}
