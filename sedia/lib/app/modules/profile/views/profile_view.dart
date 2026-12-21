import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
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
                FadeInSlide(
                  index: 1,
                  child: MenuGroup(
                    children: [
                      MenuTile(
                        icon: LucideIcons.tags,
                        title: 'Kategori barang',
                        onTap: controller.openCategories,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FadeInSlide(
                  index: 2,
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
