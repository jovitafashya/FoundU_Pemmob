import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';

/// Mendaftarkan controller bersama sebelum route aplikasi dibuka.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FoundUController>()) {
      Get.put(FoundUController(), permanent: true);
    }
  }
}
