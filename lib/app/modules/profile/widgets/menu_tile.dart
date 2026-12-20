import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_card.dart';

/// Kartu berisi beberapa [MenuTile] yang dipisah garis tipis.
class MenuGroup extends StatelessWidget {
  const MenuGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xxs),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const Divider(), children[i]],
        ],
      ),
    );
  }
}

/// Satu baris menu: ikon, judul, teks/ikon di kanan.
class MenuTile extends StatelessWidget {
  const MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailingText,
    this.trailing,
    this.color = AppColors.textPrimary,
    this.showChevron = true,
    this.loading = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color color;
  final bool showChevron;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color == AppColors.textPrimary ? AppColors.surfaceMuted : color.withValues(alpha: 0.1),
                borderRadius: AppRadius.mdAll,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong.copyWith(color: color)),
                  if (subtitle != null) Text(subtitle!, style: AppTypography.caption),
                ],
              ),
            ),
            if (trailingText != null) Text(trailingText!, style: AppTypography.caption),
            ?trailing,
            if (loading)
              const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            else if (showChevron && trailing == null)
              const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xxs),
                child: Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textTertiary),
              ),
          ],
        ),
      ),
    );
  }
}
