import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../models/found_item.dart';
import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';

/// Detail barang: berdampingan pada layar lebar, bertumpuk pada layar HP.
class DetailView extends StatelessWidget {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final item = Get.arguments as FoundItem;
    final controller = Get.find<FoundUController>();

    return Scaffold(
      appBar: const StudentAppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 760) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(36, 28, 36, 32),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: ItemArtwork(
                      category: item.category,
                      height: 470,
                      photoBytes: item.photoBytes,
                    ),
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    flex: 6,
                    child: _information(context, controller, item),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
            children: [
              ItemArtwork(
                category: item.category,
                height: 240,
                photoBytes: item.photoBytes,
              ),
              const SizedBox(height: 18),
              _information(context, controller, item),
            ],
          );
        },
      ),
    );
  }

  Widget _information(
    BuildContext context,
    FoundUController controller,
    FoundItem item,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              item.name,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: AppTheme.ink,
              ),
            ),
          ),
          StatusBadge(status: item.status),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        'Ditemukan ${formatDate(item.foundAt)} • ${_time(item.foundAt)}',
        style: const TextStyle(color: AppTheme.muted, fontSize: 12),
      ),
      const SizedBox(height: 14),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.description, style: const TextStyle(color: AppTheme.muted, height: 1.5)),
              const Divider(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 390 ? 2 : 1;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 8,
                    childAspectRatio: columns == 2 ? 2.8 : 4.8,
                    children: [
                      _detailField(Icons.sell_outlined, 'Kategori', item.category),
                      _detailField(Icons.place_outlined, 'Lokasi Penemuan', item.location),
                      _detailField(
                        Icons.location_on_outlined,
                        'Titik Pengambilan',
                        item.pickupAddress.isEmpty
                            ? item.pickupPoint
                            : '${item.pickupPoint}\n${item.pickupAddress}',
                      ),
                      _detailField(Icons.person_outline, 'Dilaporkan oleh', item.reporter),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: AppTheme.lavender,
            child: Icon(Icons.person_outline_rounded, color: AppTheme.purple),
          ),
          title: Text(item.reporter, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('Pelapor • ${item.whatsapp}'),
          trailing: const Icon(Icons.verified_user_outlined, color: AppTheme.green),
        ),
      ),
      const SizedBox(height: 16),
      if (item.status != 'Terklaim')
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () async {
              await controller.updateStatus(item, 'Terklaim');
              controller.showMessage('Barang ditandai sebagai terklaim. Hubungi pelapor untuk pengambilan.');
              Get.back();
            },
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Ini barang saya — klaim'),
          ),
        ),
      TextButton.icon(
        onPressed: () => _report(context, controller, item),
        icon: const Icon(Icons.flag_outlined, size: 18),
        label: const Text('Laporkan informasi yang tidak sesuai'),
      ),
    ],
  );

  Widget _detailField(IconData icon, String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: AppTheme.purple),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.ink, fontSize: 12)),
          ],
        ),
      ),
    ],
  );

  String _time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}.${date.minute.toString().padLeft(2, '0')} WIB';

  Future<void> _report(
    BuildContext context,
    FoundUController controller,
    FoundItem item,
  ) async {
    final reason = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Laporkan barang'),
        content: TextField(
          controller: reason,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Jelaskan alasan laporan...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Kirim')),
        ],
      ),
    );
    if (submitted == true && reason.text.trim().isNotEmpty) {
      await controller.reportItem(item, reason.text.trim());
      controller.showMessage('Laporanmu diteruskan ke admin untuk dimoderasi.');
    }
    reason.dispose();
  }
}
