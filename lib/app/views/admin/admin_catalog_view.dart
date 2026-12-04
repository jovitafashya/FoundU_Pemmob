import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/foundu_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/foundu_widgets.dart';

class AdminCatalogView extends GetView<FoundUController> {
  const AdminCatalogView({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: SectionTitle(
          initialTab == 0 ? 'Kategori' : 'Titik Pengambilan',
          subtitle: initialTab == 0
              ? 'Kelola kategori barang temuan.'
              : 'Kelola lokasi pengambilan barang temuan.',
            accentUnderline: true,
        ),
      ),
      Expanded(child: _CatalogList(isCategory: initialTab == 0)),
    ],
  );
}

class _CatalogList extends GetView<FoundUController> {
  const _CatalogList({required this.isCategory});
  final bool isCategory;

  @override
  Widget build(BuildContext context) => Obx(() {
    final values = isCategory
        ? controller.categories
        : controller.locations.map((point) => point.name).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  isCategory ? 'Tambah kategori' : 'Tambah titik pengambilan',
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (isWide)
              Card(
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingTextStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.muted,
                    ),
                    columns: [
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('NAMA')),
                      if (!isCategory) DataColumn(label: Text('LOKASI')),
                      const DataColumn(label: Text('JUMLAH BARANG')),
                      DataColumn(label: Text('AKSI')),
                    ],
                    rows: List.generate(values.length, (index) {
                      final value = values[index];
                      final relatedCount = isCategory
                          ? controller.items
                                .where((item) => item.category == value)
                                .length
                          : controller.items
                                .where((item) => item.pickupPoint == value)
                                .length;
                      return DataRow(
                        cells: [
                          DataCell(Text('${index + 1}')),
                          DataCell(
                            Text(
                              value,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!isCategory)
                            DataCell(Text(controller.locations[index].address)),
                          DataCell(
                            Chip(
                              label: Text('$relatedCount barang'),
                              visualDensity: VisualDensity.compact,
                              backgroundColor: AppTheme.lavender,
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Edit',
                                  onPressed: () => _edit(context, index: index),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppTheme.purple,
                                    size: 19,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Hapus',
                                  onPressed: () => _delete(index),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Color(0xFFD85C62),
                                    size: 19,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              )
            else
              ...List.generate(values.length, (index) {
                final value = values[index];
                final relatedCount = isCategory
                    ? controller.items
                          .where((item) => item.category == value)
                          .length
                    : controller.items
                          .where((item) => item.pickupPoint == value)
                          .length;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.lavender,
                      child: Icon(
                        isCategory
                            ? Icons.category_outlined
                            : Icons.location_on_outlined,
                        color: AppTheme.purple,
                        size: 19,
                      ),
                    ),
                    title: Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      isCategory
                          ? '$relatedCount barang terkait'
                          : '${controller.locations[index].address} • $relatedCount barang',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') _edit(context, index: index);
                        if (action == 'delete') _delete(index);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  });

  Future<void> _edit(BuildContext context, {int? index}) async {
    final input = TextEditingController(
      text: index == null
          ? ''
          : isCategory
          ? controller.categories[index]
          : controller.locations[index].name,
    );
    final addressInput = TextEditingController(
      text: !isCategory && index != null
          ? controller.locations[index].address
          : '',
    );
    final value = await showDialog<(String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${index == null ? 'Tambah' : 'Edit'} ${isCategory ? 'kategori' : 'titik pengambilan'}',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: input,
              autofocus: true,
              decoration: InputDecoration(
                labelText: isCategory ? 'Nama kategori' : 'Nama titik',
                hintText: isCategory
                    ? 'Contoh: Elektronik'
                    : 'Contoh: Pos Fakultas A',
              ),
            ),
            if (!isCategory) ...[
              const SizedBox(height: 12),
              TextField(
                controller: addressInput,
                decoration: const InputDecoration(
                  labelText: 'Lokasi / alamat',
                  hintText: 'Contoh: Lantai 1 Perpustakaan Pusat',
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              input.text.trim(),
              addressInput.text.trim(),
            )),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (value != null && value.$1.isNotEmpty) {
      if (index == null) {
        await controller.addSetting(
          category: isCategory,
          value: value.$1,
          address: value.$2,
        );
      } else {
        await controller.editSetting(
          category: isCategory,
          index: index,
          value: value.$1,
          address: value.$2,
        );
      }
    }
    input.dispose();
    addressInput.dispose();
  }

  Future<void> _delete(int index) async {
    final deleted = await controller.deleteSetting(
      category: isCategory,
      index: index,
    );
    if (!deleted) {
      controller.showMessage(
        'Data masih digunakan oleh barang. Ubah barang terkait terlebih dahulu.',
      );
    }
  }
}
