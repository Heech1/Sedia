import 'package:get/get.dart';

import '../services/auth_service.dart';
import '../services/notification_service.dart';
import 'app_routes.dart';

/// Membuka halaman yang sesuai saat notifikasi diketuk.
abstract final class NotificationNavigator {
  static void handle(String payload) {
    // Hanya navigasi jika sesi aktif (bukan di halaman login/splash).
    if (!Get.find<AuthService>().isLoggedIn) return;
    final productId = NotificationService.productIdFromPayload(payload);
    if (productId != null) {
      Get.toNamed<void>(Routes.productDetail, arguments: productId);
    } else if (payload == NotificationService.payloadRestock) {
      Get.toNamed<void>(Routes.restock);
    }
  }
}
