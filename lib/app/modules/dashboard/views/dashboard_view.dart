import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/sedia_logo.dart';
import '../../../widgets/state_views.dart';
import '../controllers/dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.bottomNavClearance),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
            child: Align(alignment: Alignment.centerLeft, child: SediaLogo()),
          ),
          Obx(
            () => PageHeader(
              subtitle: controller.greeting,
              title: controller.profile.value?.storeName ?? 'Tokoku',
            ),
          ),
          Padding(
            padding: AppSpacing.screen,
            child: AppCard(
              child: EmptyState(
                icon: LucideIcons.layoutDashboard,
                title: 'Ringkasan toko segera hadir',
                message: 'Ringkasan stok, grafik barang masuk dan keluar, serta daftar kulakan akan tampil di sini.',
                actionLabel: 'Catat stok',
                actionIcon: LucideIcons.arrowDownUp,
                onAction: controller.recordMovement,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
