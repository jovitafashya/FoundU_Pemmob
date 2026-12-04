import 'package:get/get.dart';

import '../bindings/app_binding.dart';
import '../controllers/foundu_controller.dart';
import '../views/admin_view.dart';
import '../views/detail_view.dart';
import '../views/home_view.dart';
import '../views/login_view.dart';
import '../views/profile_view.dart';
import '../views/register_view.dart';
import '../views/report_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(name: AppRoutes.register, page: () => const RegisterView()),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: AppBinding(),
    ),
    GetPage(name: AppRoutes.report, page: () => const ReportView()),
    GetPage(name: AppRoutes.detail, page: () => const DetailView()),
    GetPage(name: AppRoutes.profile, page: () => const ProfileView()),
    GetPage(
      name: AppRoutes.admin,
      page: () => Get.find<FoundUController>().isAdmin.value
          ? const AdminView()
          : const LoginView(),
    ),
  ];
}
