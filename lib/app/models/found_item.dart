import 'dart:typed_data'; // Tipe byte untuk menyimpan gambar barang yang diunggah.

// Model data satu barang temuan, dari formulir sampai ditampilkan di UI.
class FoundItem {
  const FoundItem({
    required this.id, // ID unik untuk menyimpan atau menghapus barang.
    required this.name, // Nama singkat barang.
    required this.description, // Deskripsi dan ciri-ciri barang.
    required this.category, // Kategori barang.
    required this.location, // Lokasi barang ditemukan.
    required this.pickupPoint, // Titik untuk mengambil barang.
    this.pickupAddress = '', // Alamat tambahan titik pengambilan.
    required this.reporter, // Nama mahasiswa yang melaporkan barang.
    required this.whatsapp, // Nomor kontak lama yang disimpan pada model.
    this.reporterEmail = '', // Email kampus pelapor untuk dihubungi.
    required this.foundAt, // Waktu barang ditemukan.
    this.photoBytes, // Foto barang dalam bentuk byte; boleh tidak ada.
    this.status = 'Tersedia', // Status awal barang jika belum ditentukan.
  });

  final String id; // Identitas unik record barang.
  final String name; // Nama barang yang tampil di kartu dan detail.
  final String description; // Keterangan barang yang tampil di detail.
  final String category; // Nama kategori barang.
  final String location; // Tempat barang ditemukan.
  final String pickupPoint; // Nama titik pengambilan.
  final String pickupAddress; // Rincian alamat titik pengambilan.
  final String reporter; // Nama pelapor barang.
  final String whatsapp; // Properti nomor kontak kompatibilitas data lama.
  final String reporterEmail; // Email kampus pelapor.
  final DateTime foundAt; // Tanggal dan jam barang ditemukan.
  final Uint8List? photoBytes; // Byte foto, null jika foto tidak tersedia.
  final String status; // Status seperti Tersedia atau Terklaim.

  /// Membuat salinan barang dengan beberapa nilai yang diperbarui.
  FoundItem copyWith({
    // Membuat salinan barang dengan nilai baru tanpa mengubah objek asli.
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
    id: id, // Pertahankan ID barang yang sama.
    name: name ?? this.name, // Gunakan nama baru jika diberikan.
    description:
        description ??
        this.description, // Pertahankan deskripsi lama jika tidak diubah.
    category:
        category ??
        this.category, // Pertahankan kategori lama jika tidak diubah.
    location:
        location ??
        this.location, // Pertahankan lokasi temuan lama jika tidak diubah.
    pickupPoint: pickupPoint ?? this.pickupPoint, // Pertahankan titik pengambilan lama jika tidak diubah.
    pickupAddress:
        pickupAddress ??
        this.pickupAddress, // Pertahankan alamat lama jika tidak diubah.
    reporter:
        reporter ??
        this.reporter, // Pertahankan nama pelapor jika tidak diubah.
    whatsapp:
        whatsapp ??
        this.whatsapp, // Pertahankan data kontak lama jika tidak diubah.
    reporterEmail:
        reporterEmail ??
        this.reporterEmail, // Pertahankan email pelapor jika tidak diubah.
    foundAt:
        foundAt ?? this.foundAt, // Pertahankan waktu temuan jika tidak diubah.
    photoBytes:
        photoBytes ??
        this.photoBytes, // Pertahankan foto lama jika tidak diganti.
    status: status ?? this.status, // Memungkinkan status diperbarui, misalnya menjadi Terklaim.
  );

  /// Mengubah model menjadi Map agar dapat disimpan sebagai record Hive.
  Map<String, dynamic> toMap() => {
    // Ubah model menjadi Map agar bisa disimpan di Hive.
    'id': id, // Simpan ID barang.
    'name': name, // Simpan nama barang.
    'description': description, // Simpan deskripsi barang.
    'category': category, // Simpan kategori barang.
    'location': location, // Simpan lokasi barang ditemukan.
    'pickupPoint': pickupPoint, // Simpan nama titik pengambilan.
    'pickupAddress': pickupAddress, // Simpan alamat rinci pengambilan.
    'reporter': reporter, // Simpan nama pelapor.
    'whatsapp':
        whatsapp, // Simpan properti kontak untuk kompatibilitas record lama.
    'reporterEmail': reporterEmail, // Simpan email kampus pelapor.
    'foundAt': foundAt.toIso8601String(), // Ubah waktu menjadi teks standar untuk penyimpanan.
    'photoBytes': photoBytes, // Simpan byte foto jika ada.
    'status': status, // Simpan status barang.
  };

  /// Membaca record Hive dan membentuk model barang kembali.
  factory FoundItem.fromMap(Map<dynamic, dynamic> map) {
    // Bentuk kembali model dari record Hive.
    final photo = map['photoBytes']; // Ambil foto untuk dikonversi ke Uint8List bila diperlukan.
    return FoundItem(
      id: map['id'] as String, // Baca ID wajib dari Map.
      name: map['name'] as String, // Baca nama barang.
      description: map['description'] as String, // Baca deskripsi barang.
      category: map['category'] as String, // Baca kategori barang.
      location: map['location'] as String, // Baca lokasi temuan.
      pickupPoint: map['pickupPoint'] as String, // Baca titik pengambilan.
      pickupAddress:
          map['pickupAddress'] as String? ??
          '', // Gunakan teks kosong jika alamat lama belum tersedia.
      reporter: map['reporter'] as String, // Baca nama pelapor.
      whatsapp:
          map['whatsapp']
              as String, // Baca properti kontak dari data tersimpan.
      reporterEmail:
          map['reporterEmail'] as String? ??
          '', // Dukung record lama yang belum menyimpan email.
      foundAt: DateTime.parse(
        map['foundAt'] as String,
      ), // Ubah teks tanggal menjadi DateTime.
      photoBytes: photo is Uint8List
          ? photo // Pakai foto langsung jika sudah berupa Uint8List.
          : photo is List<int>
          ? Uint8List.fromList(
              photo,
            ) // Konversi list angka lama menjadi byte foto.
          : null, // Kosongkan foto jika format data tidak dikenali.
      status:
          map['status'] as String? ??
          'Tersedia', // Isi status default untuk data lama.
    );
  }
}
