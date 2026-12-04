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
  Widget build(BuildContext context) => Obx(
    () => ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SectionTitle(
          'Admin Dashboard',
          subtitle: 'Ringkasan data platform FoundU',
          accentUnderline: true,
        ),
        const SizedBox(height: 17),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 560 ? 4 : 2;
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
                Icons.check_circle_outline,
                AppTheme.green,
              ),
              _StatData(
                'Terklaim',
                '${controller.claimedCount}',
                Icons.task_alt_rounded,
                const Color(0xFFDB8B36),
              ),
              const _StatData(
                'Mahasiswa',
                '8',
                Icons.people_outline,
                Color(0xFF4383C5),
              ),
            ];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: stats.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: columns == 2 ? 1.55 : 1.2,
              ),
              itemBuilder: (context, index) => _StatCard(stat: stats[index]),
            );
          },
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(child: SectionTitle('Barang terbaru')),
            TextButton(onPressed: onSeeAll, child: const Text('Lihat semua')),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            if (controller.items.isEmpty) {
              return const EmptyState(
                title: 'Belum ada barang',
                subtitle: 'Barang yang dilaporkan akan tampil di sini.',
              );
            }
            final recent = controller.items.take(5).toList();
            if (constraints.maxWidth > 700) {
              return Card(
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingTextStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.muted,
                    ),
                    columns: const [
                      DataColumn(label: Text('NAMA')),
                      DataColumn(label: Text('KATEGORI')),
                      DataColumn(label: Text('PELAPOR')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('TANGGAL')),
                      DataColumn(label: Text('AKSI')),
                    ],
                    rows: recent
                        .map(
                          (item) => DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              DataCell(Text(item.category)),
                              DataCell(Text(item.reporter)),
                              DataCell(StatusBadge(status: item.status)),
                              DataCell(Text(formatDate(item.foundAt))),
                              DataCell(
                                TextButton(
                                  onPressed: () => showDialog<void>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(item.name),
                                      content: Text(
                                        '${item.description}\n\nLokasi: ${item.location}\nTitik pengambilan: ${item.pickupPoint}',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Tutup'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  child: const Text('Detail'),
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
              );
            }
            return Column(
              children: recent
                  .map(
                    (item) => AdminItemTile(item: item, controller: controller),
                  )
                  .toList(),
            );
          },
        ),
      ],
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});
  final _StatData stat;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 2,
    shadowColor: AppTheme.purple.withValues(alpha: .08),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: stat.color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(stat.icon, size: 18, color: stat.color),
              ),
              const Spacer(),
              const Icon(
                Icons.trending_up_rounded,
                size: 17,
                color: AppTheme.green,
              ),
            ],
          ),
          Text(
            stat.value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppTheme.ink,
            ),
          ),
          Text(
            stat.label,
            style: const TextStyle(fontSize: 11, color: AppTheme.muted),
          ),
        ],
      ),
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
