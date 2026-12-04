import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/foundu_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/foundu_widgets.dart';

/// Daftar laporan pengguna; tabel pada layar lebar dan kartu pada HP.
class AdminModerationView extends GetView<FoundUController> {
  const AdminModerationView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final reports = controller.reports.toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const SectionTitle(
              'Laporan Moderasi',
              subtitle: 'Daftar barang yang telah dilaporkan dan dimoderasi.',
              accentUnderline: true,
            ),
            const SizedBox(height: 14),
            if (reports.isEmpty && isWide)
              _emptyReportTable()
            else if (reports.isEmpty)
              const EmptyState(
                title: 'Belum ada laporan',
                subtitle: 'Laporan pengguna akan ditampilkan di sini.',
              )
            else if (isWide)
              _reportTable(reports)
            else
              ...reports.map(_reportCard),
          ],
        );
      },
    );
  });

  Widget _reportTable(List<Map> reports) => Card(
    clipBehavior: Clip.antiAlias,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: const TextStyle(
          color: AppTheme.muted,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
        columns: const [
          DataColumn(label: Text('#')),
          DataColumn(label: Text('BARANG')),
          DataColumn(label: Text('ALASAN')),
          DataColumn(label: Text('ADMIN')),
          DataColumn(label: Text('TANGGAL')),
        ],
        rows: reports.asMap().entries.map((entry) {
          final report = entry.value;
          final handled = report['status'] == 'Dihapus';
          return DataRow(
            onSelectChanged: handled ? null : (_) => _confirmModeration(report),
            cells: [
              DataCell(Text('${entry.key + 1}')),
              DataCell(
                Text(
                  report['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              DataCell(
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 250),
                  child: Text(
                    report['reason'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(Text(report['admin'] as String)),
              DataCell(
                Text(formatDate(DateTime.parse(report['date'] as String))),
              ),
            ],
          );
        }).toList(),
      ),
    ),
  );

  Widget _emptyReportTable() => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingTextStyle: const TextStyle(
              color: AppTheme.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
            columns: const [
              DataColumn(label: Text('#')),
              DataColumn(label: Text('BARANG')),
              DataColumn(label: Text('ALASAN')),
              DataColumn(label: Text('ADMIN')),
              DataColumn(label: Text('TANGGAL')),
            ],
            rows: const [],
          ),
        ),
        const SizedBox(
          height: 72,
          child: Center(
            child: Text(
              'Belum ada laporan',
              style: TextStyle(color: AppTheme.muted),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _reportCard(Map report) {
    final handled = report['status'] == 'Dihapus';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.flag_outlined, color: Color(0xFFCC8B16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    report['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                _ModerationStatus(handled: handled),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Alasan: ${report['reason']}',
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 5),
            Text(
              '${report['admin']} • ${formatDate(DateTime.parse(report['date'] as String))}',
              style: const TextStyle(fontSize: 11, color: AppTheme.muted),
            ),
            if (!handled) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: _actionButton(report, handled),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton(Map report, bool handled) => handled
      ? const Text(
          'Selesai',
          style: TextStyle(color: AppTheme.muted, fontSize: 12),
        )
      : TextButton.icon(
          onPressed: () => controller.moderateReport(report),
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: const Text('Hapus barang'),
        );

  Future<void> _confirmModeration(Map report) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Moderasi barang'),
        content: Text(
          'Hapus laporan barang "${report['name']}" dari daftar temuan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus barang'),
          ),
        ],
      ),
    );
    if (confirm == true) await controller.moderateReport(report);
  }
}

class _ModerationStatus extends StatelessWidget {
  const _ModerationStatus({required this.handled});
  final bool handled;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: handled ? const Color(0xFFE9F5EF) : const Color(0xFFFFF4DF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      handled ? 'Ditindaklanjuti' : 'Menunggu',
      style: TextStyle(
        color: handled ? AppTheme.green : const Color(0xFFB47A17),
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
