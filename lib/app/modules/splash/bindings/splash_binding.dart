import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // `put` (bukan `lazyPut`): SplashView tidak membaca controller, jadi
    // controller harus dibuat sekarang agar `onReady` berjalan dan
    // mengarahkan ke halaman berikutnya.
    Get.put(SplashController(Get.find(), Get.find()));
  }
}
