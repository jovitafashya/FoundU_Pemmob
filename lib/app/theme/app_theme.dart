import 'package:flutter/material.dart'; // Mengakses ThemeData, Color, dan gaya komponen Flutter.

// Kumpulan warna dan gaya yang dipakai bersama oleh semua halaman FoundU.
abstract class AppTheme {
  static const purple = Color(
    0xFF5146D8,
  ); // Warna utama tombol dan ikon FoundU.
  static const deepPurple = Color(
    0xFF25204A,
  ); // Ungu gelap untuk teks atau latar aksen.
  static const lavender = Color(0xFFF0EFFF); // Ungu muda untuk panel dan ikon.
  static const ink = Color(0xFF1D2433); // Warna teks utama.
  static const muted = Color(0xFF667085); // Warna teks keterangan.
  static const green = Color(
    0xFF16866A,
  ); // Warna status tersedia atau berhasil.
  static const amber = Color(0xFFC47A12); // Warna status yang perlu perhatian.
  static const blue = Color(0xFF3478C7); // Warna aksen biru.
  static const line = Color(0xFFE6EAF0); // Warna garis batas komponen.
  static const canvas = Color(0xFFF6F8FB); // Warna latar belakang halaman.

  static ThemeData get light => ThemeData(
    // Membentuk tema terang untuk seluruh aplikasi.
    useMaterial3: true, // Aktifkan bentuk komponen Material 3.
    colorScheme: ColorScheme.fromSeed(
      seedColor: purple, // Jadikan ungu FoundU sumber skema warna.
      primary: purple, // Tetapkan warna utama untuk tombol dan fokus.
      surface: Colors.white, // Gunakan putih untuk permukaan kartu dan dialog.
    ),
    scaffoldBackgroundColor:
        canvas, // Terapkan latar abu-abu muda pada halaman.
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white, // Latar bar aplikasi.
      foregroundColor: ink, // Warna teks dan ikon di AppBar.
      surfaceTintColor: Colors.transparent, // Cegah tint otomatis Material 3.
      elevation: 0, // Hilangkan bayangan bawaan AppBar.
      shadowColor: Color(
        0x1225204A,
      ), // Warna bayangan tipis jika elevation digunakan.
      toolbarHeight: 64, // Tinggi standar header FoundU.
      centerTitle: false, // Letakkan judul mulai dari sisi kiri.
      titleTextStyle: TextStyle(
        color: ink, // Warna teks judul AppBar.
        fontWeight: FontWeight.w700, // Tebalkan judul AppBar.
        fontSize: 18, // Ukuran teks judul AppBar.
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white, // Latar semua Card.
      elevation: 0, // Hilangkan bayangan kartu agar tampilan ringan.
      shadowColor: const Color(
        0x00000000,
      ), // Jadikan bayangan kartu transparan.
      margin: EdgeInsets
          .zero, // Serahkan pengaturan jarak kartu ke layout pemanggil.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18), // Bulatkan sudut kartu.
        side: const BorderSide(
          color: line,
        ), // Beri garis tepi tipis pada kartu.
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, // Isi latar TextField dengan warna.
      fillColor: Colors.white, // Warna latar kolom input.
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ), // Jarak teks dari tepi input.
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13), // Bentuk sudut border dasar.
        borderSide: const BorderSide(color: line), // Warna garis border dasar.
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          13,
        ), // Bentuk sudut saat input belum fokus.
        borderSide: const BorderSide(
          color: line,
        ), // Warna garis saat input belum fokus.
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          13,
        ), // Pertahankan bentuk sudut saat fokus.
        borderSide: const BorderSide(
          color: purple,
          width: 1.5,
        ), // Tandai input aktif dengan garis ungu.
      ),
      hintStyle: const TextStyle(
        color: muted,
        fontSize: 14,
      ), // Gaya teks petunjuk di dalam input.
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white, // Latar navigasi bawah.
      surfaceTintColor:
          Colors.transparent, // Hilangkan tint otomatis pada navigasi.
      indicatorColor: lavender, // Latar penanda tab yang sedang dipilih.
      height: 68, // Tinggi bar navigasi bawah.
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          // Sesuaikan warna dan ketebalan label berdasarkan tab terpilih.
          color: states.contains(WidgetState.selected)
              ? purple
              : muted, // Ungu untuk tab aktif, abu-abu untuk tab lain.
          fontSize: 10, // Ukuran label navigasi.
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500, // Tab aktif lebih tebal daripada tab lainnya.
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Atur tampilan semua FilledButton.
        backgroundColor: purple, // Latar tombol utama.
        foregroundColor: Colors.white, // Warna teks dan ikon tombol.
        minimumSize: const Size(
          48,
          48,
        ), // Ukuran minimal area tombol agar mudah ditekan.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ), // Bentuk sudut tombol.
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
        ), // Tebalkan label tombol.
      ),
    ),
  );
}
