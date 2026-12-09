import 'package:flutter/material.dart'; // Menyediakan komponen layout dan kontrol Flutter.

import '../theme/app_theme.dart'; // Mengambil warna dan gaya utama FoundU.
import 'widgets/foundu_widgets.dart'; // Menggunakan logo yang dipakai bersama aplikasi.

class StartupView extends StatelessWidget {
  const StartupView({
    super.key,
    required this.error,
    required this.onRetry,
  }); // Menerima status error dan aksi coba ulang.

  final String?
  error; // Null berarti loading; berisi pesan jika inisialisasi gagal.
  final VoidCallback onRetry; // Fungsi untuk mengulang persiapan penyimpanan.

  @override
  Widget build(BuildContext context) => Scaffold(
    // Kerangka layar pembuka sebelum aplikasi siap.
    body: Center(
      // Pusatkan panel startup di layar.
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 380,
        ), // Batasi lebar isi di layar besar.
        child: Padding(
          // Beri jarak agar konten tidak menempel ke tepi.
          padding: const EdgeInsets.all(24), // Beri ruang di sekeliling isi.
          child: Column(
            // Susun ikon, logo, pesan, dan aksi secara vertikal.
            mainAxisSize: MainAxisSize.min, // Tinggi kolom menyesuaikan isi.
            children: [
              Container(
                width: 72, // Lebar kotak ikon pencarian.
                height: 72, // Tinggi kotak ikon pencarian.
                decoration: BoxDecoration(
                  color: AppTheme
                      .lavender, // Latar ikon menggunakan warna lavender.
                  borderRadius: BorderRadius.circular(
                    22,
                  ), // Bulatkan sudut kotak ikon.
                ),
                child: const Icon(
                  Icons.manage_search_rounded, // Ikon pencarian untuk identitas FoundU.
                  color: AppTheme.purple, // Warna ikon utama.
                  size: 36, // Ukuran ikon.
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
                textAlign: TextAlign.center, // Pusatkan pesan status.
                style: const TextStyle(
                  color: AppTheme.ink, // Warna teks utama.
                  fontSize: 15, // Ukuran pesan status.
                  fontWeight: FontWeight.w700, // Tebalkan pesan utama.
                ),
              ),
              const SizedBox(height: 8), // Jarak pesan utama dari keterangan.
              Text(
                error == null
                    ? 'Data lokal sedang disiapkan. Sebentar ya.'
                    : 'Periksa penyimpanan browser, lalu coba lagi.',
                textAlign: TextAlign.center, // Pusatkan penjelasan tambahan.
                style: const TextStyle(
                  color: AppTheme.muted,
                  height: 1.5,
                ), // Warna sekunder dan jarak antarbaris.
              ),
              const SizedBox(
                height: 22,
              ), // Jarak keterangan dari indikator atau tombol.
              if (error == null) // Tampilkan spinner selama proses persiapan belum gagal.
                const SizedBox(
                  width: 22, // Lebar indikator loading.
                  height: 22, // Tinggi indikator loading.
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                  ), // Tunjukkan proses sedang berjalan.
                )
              else // Tampilkan tombol jika pengguna perlu mencoba lagi.
                FilledButton.icon(
                  onPressed:
                      onRetry, // Jalankan ulang inisialisasi ketika ditekan.
                  icon: const Icon(
                    Icons.refresh_rounded,
                  ), // Ikon untuk aksi percobaan ulang.
                  label: const Text('Coba lagi'), // Label tombol.
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
