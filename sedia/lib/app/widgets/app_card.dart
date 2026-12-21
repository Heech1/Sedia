import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import 'pressable_scale.dart';

/// Kartu putih membulat dengan bayangan lembut (DESIGN.md §6.1).
///
/// [AppCard.muted] dipakai sebagai wadah kartu bertingkat.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.radius = AppRadius.xl,
    this.color = AppColors.surface,
    this.shadow = true,
    super.key,
  });

  const AppCard.muted({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
    this.onTap,
    this.radius = AppRadius.xl,
    super.key,
  }) : color = AppColors.surfaceMuted,
       shadow = false;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color color;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
        boxShadow: shadow ? AppShadows.card : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return onTap == null ? card : PressableScale(onTap: onTap, child: card);
  }
}
