import 'package:get/get.dart';

import '../../dashboard/controllers/dashboard_controller.dart';
import '../../movements/controllers/movement_history_controller.dart';
import '../../products/controllers/product_list_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/home_controller.dart';

/// Shell beranda memuat empat tab sekaligus, jadi semua controller tab
/// didaftarkan di sini.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(() => HomeController(Get.find()))
      ..lazyPut(
        () => DashboardController(Get.find(), Get.find(), Get.find(), Get.find(), Get.find(), Get.find()),
      )
      ..lazyPut(() => ProductListController(Get.find(), Get.find()))
      ..lazyPut(() => MovementHistoryController(Get.find()))
      ..lazyPut(() => ProfileController(Get.find(), Get.find(), Get.find()));
  }
}
