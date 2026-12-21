import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'app_card.dart';
import 'count_up_text.dart';

/// Kartu angka ringkasan: label kecil, angka besar, dan tren (DESIGN.md §6.3).
class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.value,
    required this.format,
    this.trend,
    this.highlighted = false,
    this.onTap,
    super.key,
  });

  final String label;
  final double value;
  final String Function(double value) format;
  final TrendChip? trend;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Nilai minus (mis. rugi) ditandai merah, kecuali di kartu biru.
    final fg = highlighted
        ? Colors.white
        : value < 0
        ? AppColors.danger
        : AppColors.textPrimary;
    return AppCard(
      color: highlighted ? AppColors.primary : AppColors.surface,
      radius: AppRadius.lg,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: highlighted ? Colors.white.withValues(alpha: 0.8) : AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CountUpText(
                    value: value,
                    format: format,
                    style: AppTypography.statValue.copyWith(color: fg),
                  ),
                ),
              ),
              if (trend != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Padding(padding: const EdgeInsets.only(bottom: 3), child: trend),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Panah naik/turun dengan persentase (biru naik, merah turun).
class TrendChip extends StatelessWidget {
  const TrendChip({required this.percent, this.onDark = false, super.key});

  /// Persentase perubahan, bertanda.
  final double percent;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final up = percent >= 0;
    final color = onDark ? Colors.white : (up ? AppColors.primary : AppColors.danger);
    final text =
        '${percent.abs() >= 100 ? percent.abs().round() : percent.abs().toStringAsFixed(1).replaceAll('.', ',')}%';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(up ? LucideIcons.arrowUp : LucideIcons.arrowDown, size: 14, color: color),
        const SizedBox(width: 2),
        Text(
          text,
          style: AppTypography.caption.copyWith(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
