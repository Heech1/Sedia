import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../shared/sub_page_scaffold.dart';
import '../controllers/notification_settings_controller.dart';
import '../widgets/menu_tile.dart';

class NotificationSettingsView extends GetView<NotificationSettingsController> {
  const NotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPageScaffold(
      title: 'Notifikasi',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
        children: [
          Obx(
            () => MenuGroup(
              children: [
                MenuTile(
                  icon: LucideIcons.triangleAlert,
                  title: 'Peringatan stok menipis',
                  subtitle: 'Muncul saat stok barang mencapai batas minimum',
                  onTap: () => controller.setLowStockAlert(!controller.lowStockAlert.value),
                  trailing: Switch(
                    value: controller.lowStockAlert.value,
                    onChanged: controller.setLowStockAlert,
                  ),
                ),
                MenuTile(
                  icon: LucideIcons.bellRing,
                  title: 'Pengingat harian',
                  subtitle: 'Ringkasan barang yang perlu dikulak setiap hari',
                  onTap: () => controller.setDailyReminder(!controller.dailyReminder.value),
                  trailing: Switch(
                    value: controller.dailyReminder.value,
                    onChanged: controller.setDailyReminder,
                  ),
                ),
                if (controller.dailyReminder.value)
                  MenuTile(
                    icon: LucideIcons.clock,
                    title: 'Jam pengingat',
                    trailingText: controller.formatTime(controller.reminderTime.value),
                    onTap: () => controller.pickTime(context),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              'Notifikasi berjalan walau HP offline, karena dijadwalkan langsung di perangkat.',
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    );
  }
}
