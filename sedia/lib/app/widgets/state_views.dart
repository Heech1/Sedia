import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'app_button.dart';

/// Kerangka bersama untuk keadaan kosong & gagal (DESIGN.md §7).
class _StateView extends StatelessWidget {
  const _StateView({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final circle = compact ? 64.0 : 88.0;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: compact ? AppSpacing.md : AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: circle,
              height: circle,
              decoration: BoxDecoration(color: iconBackground, shape: BoxShape.circle),
              child: Icon(icon, size: circle * 0.4, color: iconColor),
            ),
            SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
            Text(title, style: AppTypography.title, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: compact ? AppSpacing.md : AppSpacing.xl),
              AppButton(
                label: actionLabel!,
                icon: actionIcon,
                onPressed: onAction,
                expanded: false,
                height: 48,
                variant: compact ? AppButtonVariant.tonal : AppButtonVariant.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Keadaan kosong: ajakan, bukan permintaan maaf.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.icon = LucideIcons.packageOpen,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.compact = false,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) => _StateView(
    icon: icon,
    iconColor: AppColors.primary,
    iconBackground: AppColors.primarySoft,
    title: title,
    message: message,
    actionLabel: actionLabel,
    actionIcon: actionIcon,
    onAction: onAction,
    compact: compact,
  );
}

/// Keadaan gagal dengan tombol "Coba lagi".
class ErrorState extends StatelessWidget {
  const ErrorState({
    required this.message,
    this.onRetry,
    this.title = 'Gagal memuat data',
    this.compact = false,
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) => _StateView(
    icon: LucideIcons.triangleAlert,
    iconColor: AppColors.danger,
    iconBackground: AppColors.dangerSoft,
    title: title,
    message: message,
    actionLabel: onRetry == null ? null : 'Coba lagi',
    actionIcon: LucideIcons.rotateCcw,
    onAction: onRetry,
    compact: compact,
  );
}
