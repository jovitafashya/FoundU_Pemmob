import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final c = Get.find<FoundUController>();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF1F1FA),
    appBar: const StudentAppBar(),
    body: Obx(() {
      final visibleItems = c.filteredItems.toList();
      return RefreshIndicator(
        onRefresh: () async => c.refreshData(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1380),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
            SliverToBoxAdapter(child: _pageHeading(context)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
                child: _searchAndFilters(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 1, 18, 12),
                child: Row(
                  children: [
                    const Expanded(child: SectionTitle('Barang tersedia')),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.lavender,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 14,
                            color: AppTheme.purple,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${visibleItems.length} barang',
                            style: const TextStyle(
                              color: AppTheme.purple,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (visibleItems.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(
                  title: 'Barang belum ditemukan',
                  subtitle: 'Coba ubah kata kunci atau filter pencarianmu.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 26),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.crossAxisExtent;
                    final columns = width > 1000
                        ? 4
                        : width > 650
                        ? 3
                        : width < 370
                        ? 1
                        : 2;
                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: width < 370
                            ? 1.15
                            : width < 500
                            ? .72
                            : .95,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = visibleItems[index];
                        return FoundItemCard(
                          item: item,
                          onTap: () =>
                              Get.toNamed(AppRoutes.detail, arguments: item),
                        );
                      }, childCount: visibleItems.length),
                    );
                  },
                ),
              ),
              ],
            ),
          ),
        ),
      );
    }),
  );

  Widget _pageHeading(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final button = FilledButton.icon(
        onPressed: () => c.requireAuthentication(route: AppRoutes.report),
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('Laporkan barang'),
      );
      final title = const SectionTitle(
        'Barang Temuan',
        subtitle: 'Barang yang ditemukan di area kampus',
        accentUnderline: true,
      );
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 17, 18, 13),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEAE8FF), Color(0xFFE9F2FF)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .85)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x105146D8),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: constraints.maxWidth < 520
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 12), button],
                )
              : Row(
                  children: [Expanded(child: title), button],
                ),
        ),
      );
    },
  );

  Widget _searchAndFilters() => LayoutBuilder(
    builder: (context, constraints) {
      final isWide = constraints.maxWidth >= 760;
      final searchField = TextField(
        controller: _search,
        onChanged: c.setSearch,
        decoration: const InputDecoration(
          labelText: 'Cari barang',
          hintText: 'Ketik nama barang...',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      );
      final categoryField = Obx(
        () => _dropdown(
          label: 'Kategori',
          value: c.selectedCategory.value,
          values: ['Semua kategori', ...c.orderedCategories],
          onChanged: (value) => c.selectedCategory.value = value,
        ),
      );
      final statusField = Obx(
        () => _dropdown(
          label: 'Status',
          value: c.selectedStatus.value,
          values: const [
            'Semua status',
            'Tersedia',
            'Diverifikasi',
            'Terklaim',
          ],
          onChanged: (value) => c.selectedStatus.value = value,
        ),
      );
      return Card(
        color: const Color(0xFFF0F2FF),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: isWide
              ? Row(
                  children: [
                    Expanded(flex: 2, child: searchField),
                    const SizedBox(width: 10),
                    Expanded(child: categoryField),
                    const SizedBox(width: 10),
                    Expanded(child: statusField),
                  ],
                )
              : Column(
                  children: [
                    searchField,
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: categoryField),
                        const SizedBox(width: 9),
                        Expanded(child: statusField),
                      ],
                    ),
                  ],
                ),
        ),
      );
    },
  );

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> values,
    required ValueChanged<String> onChanged,
  }) => DropdownButtonFormField<String>(
    initialValue: values.contains(value) ? value : values.first,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: label,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    ),
    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
    items: values
        .map(
          (value) => DropdownMenuItem(
            value: value,
            child: Text(value, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList(),
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );
}
