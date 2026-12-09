import 'package:flutter/material.dart'; // Paket Flutter untuk mengatur warna dan tema.

// Warna dan aturan tampilan yang dipakai bareng di halaman FoundU.
abstract class AppTheme {
  static const purple = Color(
    0xFF5146D8,
  ); // Ungu utama buat tombol, ikon, dan highlight.
  static const deepPurple = Color(
    0xFF25204A,
  ); // Ungu gelap buat teks atau aksen tertentu.
  static const lavender = Color(
    0xFFF0EFFF,
  ); // Ungu muda buat latar panel dan ikon.
  static const ink = Color(
    0xFF1D2433,
  ); // Warna teks yang paling sering dipakai.
  static const muted = Color(
    0xFF667085,
  ); // Warna teks keterangan yang lebih lembut.
  static const green = Color(
    0xFF16866A,
  ); // Hijau buat status tersedia atau berhasil.
  static const amber = Color(
    0xFFC47A12,
  ); // Kuning-oranye buat status perhatian.
  static const blue = Color(0xFF3478C7); // Biru buat aksen tambahan.
  static const line = Color(0xFFE6EAF0); // Warna garis pemisah dan border.
  static const canvas = Color(0xFFF6F8FB); // Latar utama halaman yang abu muda.

  static ThemeData get light => ThemeData(
    // Atur gaya terang yang dipakai seluruh aplikasi.
    useMaterial3: true, // Pakai gaya komponen Material 3.
    colorScheme: ColorScheme.fromSeed(
      seedColor: purple, // Jadikan ungu FoundU dasar untuk warna turunannya.
      primary: purple, // Pakai ungu untuk tombol utama dan elemen aktif.
      surface: Colors.white, // Kartu dan dialog memakai latar putih.
    ),
    scaffoldBackgroundColor: canvas, // Latar halaman pakai abu-abu muda.
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white, // Header aplikasi berlatar putih.
      foregroundColor: ink, // Teks dan ikon header pakai warna teks utama.
      surfaceTintColor:
          Colors.transparent, // Hilangkan tint tambahan dari Material 3.
      elevation: 0, // AppBar dibuat rata tanpa bayangan.
      shadowColor: Color(
        0x1225204A,
      ), // Warna bayangan kalau nanti elevation dipakai.
      toolbarHeight: 64, // Atur tinggi header FoundU.
      centerTitle: false, // Judul dimulai dari kiri, bukan di tengah.
      titleTextStyle: TextStyle(
        color: ink, // Judul header pakai warna teks utama.
        fontWeight: FontWeight.w700, // Bikin judul lebih tegas.
        fontSize: 18, // Ukuran teks judul header.
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white, // Semua kartu memakai latar putih.
      elevation: 0, // Hilangkan bayangan supaya kartu terlihat ringan.
      shadowColor: const Color(
        0x00000000,
      ), // Pastikan kartu tidak punya bayangan.
      margin:
          EdgeInsets.zero, // Jarak kartu diatur dari widget yang memakainya.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18), // Bikin sudut kartu membulat.
        side: const BorderSide(
          color: line,
        ), // Tambahkan garis tipis di pinggir kartu.
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, // Aktifkan warna latar buat kolom input.
      fillColor: Colors.white, // Kolom input pakai latar putih.
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ), // Kasih ruang supaya teks tidak menempel ke pinggir kolom.
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13), // Sudut kolom dibuat membulat.
        borderSide: const BorderSide(
          color: line,
        ), // Garis kolom pakai warna netral.
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          13,
        ), // Bentuk kolom saat belum dipilih.
        borderSide: const BorderSide(
          color: line,
        ), // Garis kolom sebelum dipilih.
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          13,
        ), // Sudut kolom tetap membulat saat dipilih.
        borderSide: const BorderSide(
          color: purple,
          width: 1.5,
        ), // Garis ungu menunjukkan kolom sedang aktif.
      ),
      hintStyle: const TextStyle(
        color: muted,
        fontSize: 14,
      ), // Atur tampilan teks petunjuk di kolom.
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white, // Bar navigasi bawah pakai latar putih.
      surfaceTintColor: Colors.transparent, // Hilangkan tint bawaan Material 3.
      indicatorColor: lavender, // Tab aktif ditandai latar ungu muda.
      height: 68, // Atur tinggi bar navigasi.
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          // Bedakan tampilan label tab yang aktif dan yang lain.
          color: states.contains(WidgetState.selected)
              ? purple
              : muted, // Tab aktif ungu, tab lain pakai warna sekunder.
          fontSize: 10, // Ukuran teks label tab.
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500, // Label tab aktif dibuat lebih tebal.
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Samakan tampilan semua tombol utama.
        backgroundColor: purple, // Tombol utama pakai ungu FoundU.
        foregroundColor: Colors.white, // Teks dan ikon tombol pakai putih.
        minimumSize: const Size(
          48,
          48,
        ), // Biar tombol tetap cukup besar buat ditekan.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ), // Sudut tombol dibuat membulat.
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
        ), // Tebalkan tulisan di tombol.
      ),
    ),
  );
}
