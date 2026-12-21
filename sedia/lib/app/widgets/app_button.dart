import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'pressable_scale.dart';

enum AppButtonVariant { primary, secondary, tonal, danger, text }

/// Tombol standar Sedia (DESIGN.md §6.11). Saat [isLoading], tombol
/// menampilkan spinner dan tidak bisa ditekan dua kali.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.leading,
    this.isLoading = false,
    this.expanded = true,
    this.height = 54,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Widget di depan label (mis. logo), dipakai bila [icon] tidak cukup.
  final Widget? leading;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;
  final double height;

  (Color bg, Color fg, BorderSide? border) get _colors => switch (variant) {
    AppButtonVariant.primary => (AppColors.primary, Colors.white, null),
    AppButtonVariant.secondary => (
      AppColors.surface,
      AppColors.textPrimary,
      const BorderSide(color: AppColors.border),
    ),
    AppButtonVariant.tonal => (AppColors.primarySoft, AppColors.primary, null),
    AppButtonVariant.danger => (AppColors.danger, Colors.white, null),
    AppButtonVariant.text => (Colors.transparent, AppColors.primary, null),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors;
    final disabled = onPressed == null;
    final enabled = !disabled && !isLoading;

    final content = isLoading
        ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.sm),
              ] else if (icon != null) ...[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.button.copyWith(color: fg),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final button = Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll, side: border ?? BorderSide.none),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: AppRadius.mdAll,
          child: SizedBox(
            height: height,
            width: expanded ? double.infinity : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: PressableScale(onTap: enabled ? onPressed : null, child: button),
    );
  }
}
