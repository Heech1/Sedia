import 'package:get/get.dart';

import '../../dashboard/controllers/dashboard_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/home_controller.dart';

/// Shell beranda memuat semua tab sekaligus, jadi semua controller tab
/// didaftarkan di sini.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(HomeController.new)
      ..lazyPut(() => DashboardController(Get.find()))
      ..lazyPut(() => ProfileController(Get.find()));
  }
}
