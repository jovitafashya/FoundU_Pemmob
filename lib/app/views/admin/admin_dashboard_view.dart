import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/foundu_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/foundu_widgets.dart';
import 'admin_items_view.dart';

class AdminDashboardView extends GetView<FoundUController> {
  const AdminDashboardView({super.key, required this.onSeeAll});
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
    children: [
      const AdminSectionHeader(
        title: 'Ringkasan',
        subtitle: 'Pantau aktivitas dan data barang temuan kampus.',
      ),
      const SizedBox(height: 22),
      _DashboardStats(controller: controller),
      const SizedBox(height: 30),
      _RecentItems(controller: controller, onSeeAll: onSeeAll),
    ],
  );
}

class _DashboardStats extends StatelessWidget {
  const _DashboardStats({required this.controller});
  final FoundUController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final stats = [
      _StatData(
        'Total barang',
        '${controller.items.length}',
        Icons.inventory_2_outlined,
        AppTheme.purple,
      ),
      _StatData(
        'Tersedia',
        '${controller.availableCount}',
        Icons.check_circle_outline_rounded,
        AppTheme.green,
      ),
      _StatData(
        'Terklaim',
        '${controller.claimedCount}',
        Icons.task_alt_rounded,
        AppTheme.amber,
      ),
      _StatData(
        'Laporan aktif',
        '${controller.pendingReportCount}',
        Icons.flag_outlined,
        AppTheme.blue,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth < 380
            ? 1
            : 2;
        final aspectRatio = columns == 4 ? 2.0 : 1.85;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stats.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) => _StatCard(stat: stats[index]),
        );
      },
    );
  });
}

class _RecentItems extends StatelessWidget {
  const _RecentItems({required this.controller, required this.onSeeAll});
  final FoundUController controller;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) => Obx(() {
    final recent = controller.items.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Barang terbaru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink,
                ),
              ),
            ),
            TextButton(onPressed: onSeeAll, child: const Text('Lihat semua')),
          ],
        ),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          const EmptyState(
            title: 'Belum ada barang',
            subtitle: 'Barang yang dilaporkan akan tampil di sini.',
          )
        else
          for (final item in recent)
            AdminItemTile(item: item, controller: controller),
      ],
    );
  });
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});
  final _StatData stat;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppTheme.line),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: stat.color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(stat.icon, size: 20, color: stat.color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stat.value,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stat.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StatData {
  const _StatData(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;
}
