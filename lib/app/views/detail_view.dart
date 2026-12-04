import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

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
                        child: _information(controller, item),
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
              _information(controller, item),
            ],
          );
        },
      ),
    );
  }

  Widget _information(FoundUController controller, FoundItem item) => Column(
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
            child: Icon(Icons.email_outlined, color: AppTheme.purple),
          ),
          title: const Text(
            'Email kampus pelapor',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            item.reporterEmail.isEmpty
                ? 'Email belum tersedia'
                : item.reporterEmail,
          ),
          onTap: item.reporterEmail.isEmpty
              ? null
              : () => _openReporterEmail(controller, item),
          trailing: item.reporterEmail.isEmpty
              ? null
              : const Icon(Icons.open_in_new_rounded, size: 18),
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
                'Barang ditandai sebagai terklaim. Hubungi pelapor melalui email kampus untuk pengambilan.',
              );
              Get.back();
            },
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Ini barang saya · klaim'),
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

  Future<void> _openReporterEmail(
    FoundUController controller,
    FoundItem item,
  ) async {
    final uri = Uri(
      scheme: 'mailto',
      path: item.reporterEmail,
      queryParameters: {'subject': 'FoundU - ${item.name}'},
    );
    final opened = await launchUrl(uri);
    if (!opened) {
      controller.showMessage('Aplikasi email tidak tersedia di perangkat ini.');
    }
  }

}
