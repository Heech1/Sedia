import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/page_header.dart';
import '../controllers/profile_controller.dart';
import '../widgets/menu_tile.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.bottomNavClearance),
        children: [
          const PageHeader(title: 'Profil', subtitle: 'Akun dan pengaturan toko'),
          Padding(
            padding: AppSpacing.screen,
            child: Column(
              children: [
                FadeInSlide(child: _ProfileCard(controller: controller)),
                const SizedBox(height: AppSpacing.sm),
                FadeInSlide(index: 1, child: _SyncCard(controller: controller)),
                const SizedBox(height: AppSpacing.sm),
                FadeInSlide(
                  index: 2,
                  child: MenuGroup(
                    children: [
                      MenuTile(
                        icon: LucideIcons.tags,
                        title: 'Kategori barang',
                        onTap: controller.openCategories,
                      ),
                      MenuTile(
                        icon: LucideIcons.chartColumn,
                        title: 'Laporan & ekspor',
                        onTap: controller.openReports,
                      ),
                      MenuTile(
                        icon: LucideIcons.shoppingCart,
                        title: 'Daftar kulakan',
                        onTap: controller.openRestock,
                      ),
                      MenuTile(
                        icon: LucideIcons.bellRing,
                        title: 'Notifikasi',
                        onTap: controller.openNotificationSettings,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FadeInSlide(
                  index: 3,
                  child: MenuGroup(
                    children: [
                      MenuTile(
                        icon: LucideIcons.info,
                        title: 'Tentang ${AppConstants.appName}',
                        trailingText: 'v${AppConstants.appVersion}',
                        onTap: controller.openAbout,
                      ),
                      Obx(
                        () => MenuTile(
                          icon: LucideIcons.logOut,
                          title: 'Keluar',
                          color: AppColors.danger,
                          loading: controller.isLoggingOut.value,
                          showChevron: false,
                          onTap: controller.logout,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final p = controller.profile.value;
      return AppCard(
        color: AppColors.primary,
        onTap: controller.openEditProfile,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Text(
                p?.initials ?? '?',
                style: AppTypography.title.copyWith(color: AppColors.primary, fontSize: 18),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p?.storeName ?? '-',
                    style: AppTypography.title.copyWith(color: Colors.white, fontSize: 18),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p?.ownerName ?? '',
                    style: AppTypography.body.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                  Text(
                    p?.email ?? '',
                    style: AppTypography.caption.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: const Icon(LucideIcons.pencil, size: 16, color: Colors.white),
            ),
          ],
        ),
      );
    });
  }
}

class _SyncCard extends StatelessWidget {
  const _SyncCard({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final online = controller.isOnline.value;
      final syncing = controller.isSyncing.value;
      final pending = controller.pendingCount.value;
      final last = controller.lastSyncedAt.value;

      final (IconData icon, Color color, Color soft, String title) = switch ((online, pending)) {
        (false, _) => (LucideIcons.cloudOff, AppColors.neutral, AppColors.neutralSoft, 'Mode offline'),
        (true, > 0) => (
          LucideIcons.cloud,
          AppColors.warning,
          AppColors.warningSoft,
          '$pending perubahan menunggu',
        ),
        _ => (LucideIcons.cloud, AppColors.success, AppColors.successSoft, 'Semua data tersinkron'),
      };

      return AppCard(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: soft, borderRadius: AppRadius.mdAll),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong),
                  Text(
                    // Saat offline, jumlah perubahan yang tertunda lebih penting.
                    !online && pending > 0
                        ? '$pending perubahan menunggu dikirim'
                        : last == null
                        ? 'Belum pernah sinkron'
                        : 'Terakhir ${Formatters.dayHeader(last).toLowerCase()}, ${Formatters.time(last)}',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            if (syncing)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xs),
                child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else
              IconButton(
                tooltip: 'Sinkronkan sekarang',
                onPressed: controller.syncNow,
                icon: const Icon(LucideIcons.refreshCw, size: 20, color: AppColors.primary),
              ),
          ],
        ),
      );
    });
  }
}
