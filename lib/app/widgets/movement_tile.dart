import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/utils/formatters.dart';
import '../data/models/enums.dart';
import '../data/models/stock_movement.dart';

/// Tampilan visual untuk setiap jenis mutasi.
extension MovementTypeStyle on MovementType {
  IconData get icon => switch (this) {
    MovementType.initial => LucideIcons.packagePlus,
    MovementType.stockIn => LucideIcons.arrowDownLeft,
    MovementType.stockOut => LucideIcons.arrowUpRight,
    MovementType.adjust => LucideIcons.scale,
  };

  Color get color => switch (this) {
    MovementType.initial || MovementType.stockIn => AppColors.primary,
    MovementType.stockOut => AppColors.danger,
    MovementType.adjust => AppColors.neutral,
  };

  Color get softColor => switch (this) {
    MovementType.initial || MovementType.stockIn => AppColors.primarySoft,
    MovementType.stockOut => AppColors.dangerSoft,
    MovementType.adjust => AppColors.neutralSoft,
  };
}

/// Baris riwayat mutasi (DESIGN.md §6.8).
class MovementTile extends StatelessWidget {
  const MovementTile({required this.movement, this.onTap, this.showProduct = true, super.key});

  final StockMovement movement;
  final VoidCallback? onTap;
  final bool showProduct;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    final sign = m.isIncrease ? '+' : '−';
    final deltaColor = m.isIncrease ? AppColors.primary : AppColors.danger;
    final title = showProduct ? m.productName : m.reason.label;
    final subtitle = showProduct
        ? '${m.reason.label} · ${Formatters.time(m.createdAt)}'
        : Formatters.dateTime(m.createdAt);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: m.type.softColor, shape: BoxShape.circle),
              child: Icon(m.type.icon, size: 18, color: m.type.color),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(subtitle, style: AppTypography.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign${Formatters.quantity(m.delta.abs())} ${m.unit}',
                  style: AppTypography.bodyStrong.copyWith(color: deltaColor),
                ),
                Text(
                  'stok ${Formatters.quantity(m.stockBefore)} → ${Formatters.quantity(m.stockAfter)}',
                  style: AppTypography.micro,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
