import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/foundu_controller.dart';
import '../../models/found_item.dart';
import '../../services/foundu_storage.dart';
import '../../theme/app_theme.dart';
import '../widgets/foundu_widgets.dart';

class AdminItemsView extends GetView<FoundUController> {
  const AdminItemsView({super.key});

  @override
  Widget build(BuildContext context) => Obx(
    () => ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SectionTitle(
          'Barang terbaru',
          subtitle: 'Perbarui status atau hapus data barang.',
        ),
        const SizedBox(height: 14),
        if (controller.items.isEmpty)
          const EmptyState(
            title: 'Belum ada barang',
            subtitle: 'Laporan barang akan tampil di sini.',
          )
        else
          ...controller.items.map(
            (item) => AdminItemTile(item: item, controller: controller),
          ),
      ],
    ),
  );
}

class AdminItemTile extends StatelessWidget {
  const AdminItemTile({
    super.key,
    required this.item,
    required this.controller,
  });
  final FoundItem item;
  final FoundUController controller;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 9),
    child: ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppTheme.lavender,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.inventory_2_outlined, color: AppTheme.purple),
      ),
      title: Text(
        item.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${item.category} • ${formatDate(item.foundAt)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          if (value == 'delete') {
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
            if (confirmed == true) {
              await FoundUStorage.deleteItem(item.id);
              controller.refreshData();
            }
          } else {
            await controller.updateStatus(item, value);
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'Tersedia', child: Text('Tersedia')),
          PopupMenuItem(value: 'Diverifikasi', child: Text('Diverifikasi')),
          PopupMenuItem(value: 'Terklaim', child: Text('Terklaim')),
          PopupMenuDivider(),
          PopupMenuItem(value: 'delete', child: Text('Hapus')),
        ],
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatusBadge(status: item.status),
              const Icon(Icons.more_horiz_rounded, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    ),
  );
}
