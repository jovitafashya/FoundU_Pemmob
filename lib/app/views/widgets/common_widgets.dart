import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/foundu_controller.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Format tanggal pendek untuk kartu dan tabel barang.
String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_months[date.month - 1]} ${date.year}';

/// Logo FoundU yang dipakai pada header dan halaman masuk.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false, this.inverse = true});

  final bool compact;
  final bool inverse;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.search_rounded,
        color: inverse ? const Color(0xFF8AB4FF) : AppTheme.purple,
        size: compact ? 27 : 39,
      ),
      SizedBox(width: compact ? 5 : 8),
      Text(
        'FoundU',
        style: TextStyle(
          fontSize: compact ? 19 : 29,
          fontWeight: FontWeight.w900,
          color: inverse ? const Color(0xFF70A9F3) : AppTheme.deepPurple,
          letterSpacing: -0.8,
        ),
      ),
    ],
  );
}

/// Header gelap yang dipakai bersama oleh seluruh halaman mahasiswa.
class StudentAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StudentAppBar({super.key, this.title, this.showProfileAction = true});

  final String? title;
  final bool showProfileAction;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 380;
    final titleText = title;
    return AppBar(
      titleSpacing: 12,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandMark(compact: true, inverse: false),
          if (!compact && titleText != null && titleText.isNotEmpty) ...[
            const SizedBox(width: 10),
            Container(width: 1, height: 23, color: AppTheme.line),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                titleText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (showProfileAction)
          IconButton(
            tooltip: 'Profil',
            onPressed: () => Get.find<FoundUController>().requireAuthentication(
              route: AppRoutes.profile,
            ),
            icon: const Icon(Icons.account_circle_outlined, size: 25),
          ),
        const SizedBox(width: 5),
      ],
    );
  }
}

/// Panel header konsisten untuk tiap halaman pengelolaan admin.
class AdminSectionHeader extends StatelessWidget {
  const AdminSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEAE8FF), Color(0xFFE9F2FF)],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: .85)),
    ),
    child: SectionTitle(title, subtitle: subtitle, accentUnderline: true),
  );
}

/// Judul halaman dengan subjudul opsional.
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.subtitle,
    this.accentUnderline = false,
  });

  final String title;
  final String? subtitle;
  final bool accentUnderline;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (accentUnderline)
        IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: double.infinity,
                height: 3,
                decoration: BoxDecoration(
                  color: AppTheme.purple,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        )
      else
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.ink,
          ),
        ),
      if (subtitle != null) ...[
        const SizedBox(height: 5),
        Text(
          subtitle!,
          style: const TextStyle(color: AppTheme.muted, height: 1.4),
        ),
      ],
    ],
  );
}

/// Label kecil untuk status Tersedia, Diverifikasi, atau Terklaim.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'Tersedia' => AppTheme.green,
      'Diverifikasi' => const Color(0xFFCC8B16),
      _ => AppTheme.muted,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Pesan yang tampil saat hasil pencarian atau daftar masih kosong.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 54, horizontal: 20),
    child: Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            color: AppTheme.lavender,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.search_off_rounded,
            size: 36,
            color: AppTheme.purple,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppTheme.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.muted, height: 1.4),
        ),
      ],
    ),
  );
}
