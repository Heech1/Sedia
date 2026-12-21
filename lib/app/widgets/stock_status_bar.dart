import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../data/models/enums.dart';
import 'stock_status_badge.dart';

/// Bar bertumpuk yang menunjukkan porsi barang Aman / Menipis / Habis.
///
/// Contoh: 3 aman, 1 menipis, 0 habis → bar 75% hijau, 25% oranye.
class StockStatusBar extends StatelessWidget {
  const StockStatusBar({
    required this.safe,
    required this.low,
    required this.empty,
    this.height = 10,
    super.key,
  });

  final int safe;
  final int low;
  final int empty;
  final double height;

  @override
  Widget build(BuildContext context) {
    final parts = [
      (safe, StockStatus.safe.color),
      (low, StockStatus.low.color),
      (empty, StockStatus.empty.color),
    ].where((p) => p.$1 > 0).toList();

    return ClipRRect(
      borderRadius: AppRadius.fullAll,
      child: SizedBox(
        height: height,
        child: parts.isEmpty
            ? const ColoredBox(color: AppColors.gaugeEmpty, child: SizedBox.expand())
            : Row(
                // stretch: tanpa ini kotak warna (tanpa child) tingginya 0.
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, (count, color)) in parts.indexed) ...[
                    if (index > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: count,
                      child: ColoredBox(color: color),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Keterangan warna: ● Aman  ● Menipis  ● Habis.
class StockStatusLegend extends StatelessWidget {
  const StockStatusLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xxs,
      children: [
        for (final status in StockStatus.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: status.color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(status.label, style: AppTypography.caption),
            ],
          ),
      ],
    );
  }
}
