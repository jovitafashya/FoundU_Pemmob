import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 61,
      titleSpacing: 15,
      title: Obx(
        () => Row(
          children: [
            const BrandMark(compact: true),
            const SizedBox(width: 15),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _navTab(0, 'Barang Temuan', Icons.inventory_2_outlined),
                    _navTab(1, 'Dashboard', Icons.dashboard_outlined),
                    _navTab(2, 'Kategori', Icons.sell_outlined),
                    _navTab(3, 'Titik Pengambilan', Icons.place_outlined),
                    _navTab(
                      4,
                      'Laporan',
                      Icons.flag_outlined,
                      badge: controller.pendingReportCount,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        PopupMenuButton<String>(
          tooltip: 'Menu administrator',
          onSelected: (value) {
            if (value == 'logout') controller.logout();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'logout',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.logout_rounded),
                title: Text('Keluar'),
              ),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: MediaQuery.sizeOf(context).width > 740
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.account_circle_outlined, size: 18),
                      SizedBox(width: 6),
                      Text('Administrator', style: TextStyle(fontSize: 12)),
                      Icon(Icons.arrow_drop_down_rounded),
                    ],
                  )
                : const Icon(Icons.more_vert_rounded),
          ),
        ),
      ],
    ),
    body: IndexedStack(
      index: selectedTab,
      children: [
        const AdminItemsView(),
        AdminDashboardView(onSeeAll: () => setState(() => selectedTab = 0)),
        const AdminCatalogView(initialTab: 0),
        const AdminCatalogView(initialTab: 1),
        const AdminModerationView(),
      ],
    ),
  );

  Widget _navTab(int index, String label, IconData icon, {int badge = 0}) =>
      Padding(
        padding: const EdgeInsets.only(right: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: () => setState(() => selectedTab = index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: selectedTab == index
                  ? const Color(0xFF403477)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selectedTab == index
                      ? Colors.white
                      : const Color(0xFFD4CFF0),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: selectedTab == index
                        ? Colors.white
                        : const Color(0xFFD4CFF0),
                    fontSize: 12,
                    fontWeight: selectedTab == index
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                if (badge > 0) ...[
                  const SizedBox(width: 5),
                  CircleAvatar(
                    radius: 8,
                    backgroundColor: const Color(0xFFE36B76),
                    child: Text(
                      '$badge',
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}
