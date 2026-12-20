import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/circle_icon_button.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/sedia_logo.dart';

/// Kerangka bersama halaman Masuk, Daftar, dan Lupa kata sandi.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.showBack = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: FadeInSlide(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (showBack) ...[
                            CircleIconButton(
                              icon: LucideIcons.arrowLeft,
                              onPressed: Get.back<void>,
                              tooltip: 'Kembali',
                              size: 40,
                              background: AppColors.surface,
                            ),
                            const Spacer(),
                          ],
                          const SediaLogo(),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Text(title, style: AppTypography.headline.copyWith(fontSize: 28)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(subtitle, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppSpacing.xl),
                      child,
                      const Spacer(),
                      if (footer != null) ...[const SizedBox(height: AppSpacing.lg), footer!],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Teks "Belum punya akun? Daftar".
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({required this.text, required this.action, required this.onTap, super.key});

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: AppTypography.body.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
