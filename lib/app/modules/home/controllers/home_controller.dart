import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../routes/app_routes.dart';
import '../../../routes/notification_navigator.dart';
import '../../../services/notification_service.dart';
import '../../../widgets/app_bottom_nav.dart';

/// Mengatur tab navigasi bawah. Tab "Scan" membuka halaman pemindai,
/// bukan berpindah tab.
class HomeController extends GetxController {
  HomeController(this._notifications);

  final NotificationService _notifications;

  static const int scanIndex = 2;

  static const List<AppNavItem> navItems = [
    AppNavItem(icon: LucideIcons.house, label: 'Beranda'),
    AppNavItem(icon: LucideIcons.package, label: 'Barang'),
    AppNavItem(icon: LucideIcons.scanLine, label: 'Scan'),
    AppNavItem(icon: LucideIcons.history, label: 'Riwayat'),
    AppNavItem(icon: LucideIcons.userRound, label: 'Profil'),
  ];

  final RxInt currentIndex = 0.obs;

  /// Indeks halaman di `IndexedStack` (tanpa tab Scan).
  int get pageIndex => currentIndex.value > scanIndex ? currentIndex.value - 1 : currentIndex.value;

  @override
  void onReady() {
    super.onReady();
    _notifications.requestPermission();
    final payload = _notifications.consumeLaunchPayload();
    if (payload != null) NotificationNavigator.handle(payload);
  }

  void onNavTap(int index) {
    if (index == scanIndex) {
      openScanner();
      return;
    }
    currentIndex.value = index;
  }

  void goToTab(int index) => onNavTap(index);

  void openScanner() => Get.toNamed<void>(Routes.scanner);
}
