import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../theme/app_theme.dart';
import 'admin/admin_catalog_view.dart';
import 'admin/admin_dashboard_view.dart';
import 'admin/admin_items_view.dart';
import 'admin/admin_moderation_view.dart';
import 'widgets/foundu_widgets.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  final controller = Get.find<FoundUController>();
  int selectedTab = 1;

  static const _destinations = [
    (label: 'Barang', icon: Icons.inventory_2_outlined),
    (label: 'Ringkasan', icon: Icons.space_dashboard_outlined),
    (label: 'Kategori', icon: Icons.sell_outlined),
    (label: 'Titik', icon: Icons.location_on_outlined),
    (label: 'Laporan', icon: Icons.flag_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            const BrandMark(compact: true, inverse: false),
            if (MediaQuery.sizeOf(context).width >= 360) ...[
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.lavender,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    color: AppTheme.purple,
                    fontSize: 10,
                    letterSpacing: .7,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (isDesktop)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: Text(
                  'Administrator',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: controller.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final content = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: IndexedStack(
                index: selectedTab,
                children: [
                  const AdminItemsView(),
                  AdminDashboardView(
                    onSeeAll: () => setState(() => selectedTab = 0),
                  ),
                  const AdminCatalogView(initialTab: 0),
                  const AdminCatalogView(initialTab: 1),
                  const AdminModerationView(),
                ],
              ),
            ),
          );

          if (constraints.maxWidth >= 1000) {
            return Row(
              children: [
                _AdminSidebar(
                  selectedTab: selectedTab,
                  onSelected: (index) => setState(() => selectedTab = index),
                ),
                Expanded(child: content),
              ],
            );
          }

          return content;
        },
      ),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: selectedTab,
              onDestinationSelected: (index) =>
                  setState(() => selectedTab = index),
              destinations: [
                for (var i = 0; i < _destinations.length; i++)
                  NavigationDestination(
                    icon: Icon(_destinations[i].icon),
                    selectedIcon: Icon(_destinations[i].icon),
                    label: _destinations[i].label,
                  ),
              ],
            ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({required this.selectedTab, required this.onSelected});

  final int selectedTab;
  final ValueChanged<int> onSelected;

  static const _items = [
    (label: 'Barang temuan', icon: Icons.inventory_2_outlined),
    (label: 'Ringkasan', icon: Icons.space_dashboard_outlined),
    (label: 'Kategori', icon: Icons.sell_outlined),
    (label: 'Titik pengambilan', icon: Icons.location_on_outlined),
    (label: 'Laporan', icon: Icons.flag_outlined),
  ];

  @override
  Widget build(BuildContext context) => Container(
    width: 248,
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(right: BorderSide(color: AppTheme.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 24, 18, 8),
          child: Text(
            'PENGELOLAAN',
            style: TextStyle(
              color: AppTheme.muted,
              fontSize: 10,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        for (var i = 0; i < _items.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                selected: selectedTab == i,
                selectedTileColor: AppTheme.lavender,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(
                  _items[i].icon,
                  color: selectedTab == i ? AppTheme.purple : AppTheme.muted,
                ),
                title: Text(_items[i].label),
                onTap: () => onSelected(i),
              ),
            ),
          ),
        const Spacer(),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.all(18),
          child: Text(
            'FoundU · Lost & Found Kampus',
            style: TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
        ),
      ],
    ),
  );
}
