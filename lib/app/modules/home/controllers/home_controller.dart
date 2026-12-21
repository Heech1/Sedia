import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../widgets/app_bottom_nav.dart';

/// Mengatur tab navigasi bawah.
class HomeController extends GetxController {
  static const List<AppNavItem> navItems = [
    AppNavItem(icon: LucideIcons.house, label: 'Beranda'),
    AppNavItem(icon: LucideIcons.userRound, label: 'Profil'),
  ];

  final RxInt currentIndex = 0.obs;

  int get pageIndex => currentIndex.value;

  void onNavTap(int index) => currentIndex.value = index;
}
