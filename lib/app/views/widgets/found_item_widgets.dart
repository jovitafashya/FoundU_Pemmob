import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../models/found_item.dart';
import '../../theme/app_theme.dart';
import 'common_widgets.dart';

/// Menampilkan foto barang atau ilustrasi kategori sebagai placeholder.
class ItemArtwork extends StatelessWidget {
  const ItemArtwork({
    super.key,
    required this.category,
    this.height = 130,
    this.photoBytes,
  });

  final String category;
  final double height;
  final Uint8List? photoBytes;

  @override
  Widget build(BuildContext context) {
    if (photoBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Image.memory(photoBytes!, fit: BoxFit.cover),
        ),
      );
    }

    final icon = switch (category) {
      'Elektronik' => Icons.headphones_rounded,
      'Dokumen' => Icons.badge_rounded,
      'Aksesori' => Icons.account_balance_wallet_rounded,
      'Perhiasan' => Icons.auto_awesome_rounded,
      _ => Icons.inventory_2_rounded,
    };

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3EFFF), Color(0xFFE6DEFF)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            top: -20,
            child: Icon(
              Icons.circle,
              size: 120,
              color: Colors.white.withValues(alpha: .3),
            ),
          ),
          Center(
            child: Icon(
              icon,
              size: 52,
              color: AppTheme.purple.withValues(alpha: .75),
            ),
          ),
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                category,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.deepPurple,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu barang pada daftar temuan mahasiswa.
class FoundItemCard extends StatelessWidget {
  const FoundItemCard({super.key, required this.item, required this.onTap});

  final FoundItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ItemArtwork(
            category: item.category,
            height: 145,
            photoBytes: item.photoBytes,
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF8F5FF), Color(0xFFF0F5FF)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    StatusBadge(status: item.status),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 15,
                      color: AppTheme.muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  formatDate(item.foundAt),
                  style: const TextStyle(color: AppTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
