import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../models/found_item.dart';
import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';

class DetailView extends StatelessWidget {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final argument = Get.arguments;
    if (argument is! FoundItem) {
      return Scaffold(
        appBar: const StudentAppBar(title: 'Detail barang'),
        body: const EmptyState(
          title: 'Barang tidak ditemukan',
          subtitle: 'Kembali ke daftar dan pilih barang yang ingin dilihat.',
        ),
      );
    }

    final item = argument;
    final controller = Get.find<FoundUController>();

    return Scaffold(
      appBar: const StudentAppBar(title: 'Detail barang'),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 760) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(32, 28, 32, 36),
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
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 6,
                        child: _information(context, controller, item),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              ItemArtwork(
                category: item.category,
                height: 220,
                photoBytes: item.photoBytes,
              ),
              const SizedBox(height: 22),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 25,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          StatusBadge(status: item.status),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        'Ditemukan ${formatDate(item.foundAt)} · ${_time(item.foundAt)}',
        style: const TextStyle(color: AppTheme.muted, fontSize: 13),
      ),
      const SizedBox(height: 18),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tentang barang',
                style: TextStyle(
                  color: AppTheme.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                item.description,
                style: const TextStyle(
                  color: AppTheme.muted,
                  height: 1.55,
                  fontSize: 14,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(height: 1),
              ),
              const Text(
                'Informasi barang',
                style: TextStyle(
                  color: AppTheme.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final fields = [
                    _detailField(
                      Icons.sell_outlined,
                      'Kategori',
                      item.category,
                    ),
                    _detailField(
                      Icons.place_outlined,
                      'Lokasi ditemukan',
                      item.location,
                    ),
                    _detailField(
                      Icons.location_on_outlined,
                      'Titik pengambilan',
                      item.pickupAddress.isEmpty
                          ? item.pickupPoint
                          : '${item.pickupPoint}\n${item.pickupAddress}',
                    ),
                    _detailField(
                      Icons.person_outline,
                      'Dilaporkan oleh',
                      item.reporter,
                    ),
                  ];
                  if (constraints.maxWidth >= 500) {
                    final fieldWidth = (constraints.maxWidth - 16) / 2;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 18,
                      children: [
                        for (final field in fields)
                          SizedBox(width: fieldWidth, child: field),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < fields.length; i++) ...[
                        if (i > 0) const Divider(height: 20),
                        fields[i],
                      ],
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),
          leading: const CircleAvatar(
            backgroundColor: AppTheme.lavender,
            child: Icon(Icons.person_outline_rounded, color: AppTheme.purple),
          ),
          title: Text(
            item.reporter,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('Pelapor · ${item.whatsapp}'),
          trailing: const Icon(
            Icons.verified_user_outlined,
            color: AppTheme.green,
          ),
        ),
      ),
      const SizedBox(height: 16),
      if (item.status != 'Terklaim')
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () async {
              if (!controller.isAuthenticated.value) {
                controller.requireAuthentication();
                return;
              }
              await controller.updateStatus(item, 'Terklaim');
              controller.showMessage(
                'Barang ditandai sebagai terklaim. Hubungi pelapor untuk pengambilan.',
              );
              Get.back();
            },
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Ini barang saya · klaim'),
          ),
        ),
      Align(
        alignment: Alignment.center,
        child: TextButton.icon(
          onPressed: () {
            if (!controller.isAuthenticated.value) {
              controller.requireAuthentication();
              return;
            }
            _report(context, controller, item);
          },
          icon: const Icon(Icons.flag_outlined, size: 18),
          label: const Text('Laporkan informasi yang tidak sesuai'),
        ),
      ),
    ],
  );

  Widget _detailField(IconData icon, String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppTheme.lavender,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 17, color: AppTheme.purple),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.ink,
                fontSize: 14,
                height: 1.35,
              ),
            ),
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
          decoration: const InputDecoration(
            hintText: 'Jelaskan alasan laporan...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kirim'),
          ),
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
