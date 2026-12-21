import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../dashboard/views/dashboard_view.dart';
import '../../movements/views/movement_history_view.dart';
import '../../products/views/product_list_view.dart';
import '../../profile/views/profile_view.dart';
import '../../../widgets/app_bottom_nav.dart';
import '../controllers/home_controller.dart';

/// Shell utama: konten tab di belakang, navigasi pil melayang di depan.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Obx(
        () => IndexedStack(
          index: controller.pageIndex,
          children: const [DashboardView(), ProductListView(), MovementHistoryView(), ProfileView()],
        ),
      ),
      bottomNavigationBar: Obx(
        () => AppBottomNav(
          items: HomeController.navItems,
          currentIndex: controller.currentIndex.value,
          onTap: controller.onNavTap,
        ),
      ),
    );
  }
}
