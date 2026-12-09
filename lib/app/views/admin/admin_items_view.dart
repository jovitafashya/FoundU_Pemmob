import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/foundu_controller.dart';
import '../../models/found_item.dart';
import '../../theme/app_theme.dart';
import '../widgets/foundu_widgets.dart';

// Halaman ini dipakai admin untuk melihat semua barang temuan yang tersimpan.
class AdminItemsView extends GetView<FoundUController> {
  const AdminItemsView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    // Obx bikin daftar ikut diperbarui kalau data barang di controller berubah.
    final items = controller.items.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
      children: [
        const AdminSectionHeader(
          title: 'Barang temuan',
          subtitle: 'Kelola status dan informasi barang yang dilaporkan.',
        ),
        const SizedBox(height: 20),
        // Kalau datanya masih kosong, kasih info supaya halaman tidak terlihat kosong.
        if (items.isEmpty)
          const EmptyState(
            title: 'Belum ada barang',
            subtitle: 'Laporan barang baru akan muncul di sini.',
          )
        else
          // Kalau ada data, satu barang ditampilkan dalam satu kartu admin.
          for (final item in items)
            AdminItemTile(item: item, controller: controller),
      ],
    );
  });
}

// Kartu ringkas untuk menampilkan satu barang beserta menu pengelolaannya.
class AdminItemTile extends StatelessWidget {
  const AdminItemTile({
    super.key,
    required this.item,
    required this.controller,
  });

  // Data barang dan controller diperlukan agar admin bisa mengubah status atau menghapusnya.
  final FoundItem item;
  final FoundUController controller;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ikon kartu disesuaikan dengan kategori barang.
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.lavender,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _iconFor(item.category),
              color: AppTheme.purple,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${item.category} · ${formatDate(item.foundAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
                const SizedBox(height: 9),
                StatusBadge(status: item.status),
              ],
            ),
          ),
          // Menu ini menyediakan aksi yang bisa dilakukan admin pada barang ini.
          PopupMenuButton<String>(
            tooltip: 'Kelola barang',
            icon: const Icon(Icons.more_horiz_rounded, color: AppTheme.muted),
            onSelected: (value) async {
              if (value == 'delete') {
                // Minta konfirmasi dulu supaya barang tidak terhapus karena salah tekan.
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus barang?'),
                    content: Text('Data ${item.name} akan dihapus.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                // Data baru dihapus kalau admin memilih tombol Hapus.
                if (confirmed == true) await controller.deleteItem(item.id);
              } else {
                // Pilihan status lain langsung diteruskan ke controller.
                await controller.updateStatus(item, value);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Tersedia', child: Text('Tersedia')),
              PopupMenuItem(value: 'Diverifikasi', child: Text('Diverifikasi')),
              PopupMenuItem(value: 'Terklaim', child: Text('Terklaim')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'delete', child: Text('Hapus barang')),
            ],
          ),
        ],
      ),
    ),
  );

  // Memilih ikon berdasarkan kategori, dan memakai ikon kotak sebagai pilihan umum.
  IconData _iconFor(String category) => switch (category) {
    'Elektronik' => Icons.devices_outlined,
    'Dokumen' => Icons.badge_outlined,
    'Aksesori' => Icons.watch_outlined,
    'Perhiasan' => Icons.auto_awesome_outlined,
    _ => Icons.inventory_2_outlined,
  };
}
