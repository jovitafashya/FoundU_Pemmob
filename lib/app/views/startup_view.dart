import 'package:flutter/material.dart'; // Paket Flutter buat nyusun tampilan ini.

import '../theme/app_theme.dart'; // Ambil warna yang sudah dipakai di aplikasi.
import 'widgets/foundu_widgets.dart'; // Pakai logo FoundU yang sama dengan halaman lain.

class StartupView extends StatelessWidget {
  const StartupView({
    super.key,
    required this.error,
    required this.onRetry,
  }); // Terima info error dan fungsi buat mencoba lagi.

  final String? error; // Kalau null berarti masih loading; kalau ada teks berarti proses gagal.
  final VoidCallback onRetry; // Dipanggil saat tombol Coba lagi ditekan.

  @override
  Widget build(BuildContext context) => Scaffold(
    // Tampilkan layar sementara selagi aplikasi menyiapkan data.
    body: Center(
      // Posisikan isi layar pembuka di tengah.
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 380,
        ), // Biar isi tidak terlalu melebar di layar besar.
        child: Padding(
          // Kasih jarak supaya konten tidak menempel ke pinggir layar.
          padding: const EdgeInsets.all(24), // Jaraknya sama di setiap sisi.
          child: Column(
            // Susun ikon, logo, pesan, lalu tombol dari atas ke bawah.
            mainAxisSize:
                MainAxisSize.min, // Tinggi kolom cukup mengikuti isinya.
            children: [
              Container(
                width: 72, // Lebar kotak ikon.
                height: 72, // Tinggi kotak ikon.
                decoration: BoxDecoration(
                  color:
                      AppTheme.lavender, // Pakai ungu muda sebagai latar ikon.
                  borderRadius: BorderRadius.circular(
                    22,
                  ), // Bikin sudut kotak ikon lebih lembut.
                ),
                child: const Icon(
                  Icons.manage_search_rounded, // Ikonnya menggambarkan pencarian barang.
                  color: AppTheme.purple, // Gunakan ungu utama FoundU.
                  size: 36, // Atur ukuran ikonnya.
                ),
              ),
              const SizedBox(height: 18), // Jarak ikon dari logo.
              const BrandMark(
                inverse: false,
              ), // Tampilkan logo FoundU pada latar terang.
              const SizedBox(height: 10), // Jarak logo dari pesan.
              Text(
                error == null
                    ? 'Menyiapkan ruang temuan kampus…'
                    : 'FoundU belum dapat dibuka',
                textAlign:
                    TextAlign.center, // Biar pesan status tetap rapi di tengah.
                style: const TextStyle(
                  color: AppTheme.ink, // Pakai warna teks utama.
                  fontSize: 15, // Atur ukuran pesan status.
                  fontWeight:
                      FontWeight.w700, // Tebalkan supaya pesan mudah terlihat.
                ),
              ),
              const SizedBox(
                height: 8,
              ), // Kasih jarak antara judul dan penjelasannya.
              Text(
                error == null
                    ? 'Data lokal sedang disiapkan. Sebentar ya.'
                    : 'Periksa penyimpanan browser, lalu coba lagi.',
                textAlign: TextAlign.center, // Letakkan penjelasan di tengah.
                style: const TextStyle(
                  color: AppTheme.muted,
                  height: 1.5,
                ), // Pakai warna lembut dan jarak baris yang nyaman dibaca.
              ),
              const SizedBox(
                height: 22,
              ), // Pisahkan penjelasan dari indikator atau tombol.
              if (error ==
                  null) // Kalau belum ada error, tampilkan tanda loading.
                const SizedBox(
                  width: 22, // Lebar lingkaran loading.
                  height: 22, // Tinggi lingkaran loading.
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                  ), // Biar pengguna tahu prosesnya masih berjalan.
                )
              else // Kalau proses gagal, kasih pilihan untuk mencoba lagi.
                FilledButton.icon(
                  onPressed: onRetry, // Jalankan ulang proses persiapannya.
                  icon: const Icon(
                    Icons.refresh_rounded,
                  ), // Tampilkan ikon refresh pada tombol.
                  label: const Text(
                    'Coba lagi',
                  ), // Teks tombol yang dibaca pengguna.
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
