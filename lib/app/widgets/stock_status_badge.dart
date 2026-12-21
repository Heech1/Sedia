import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../data/models/enums.dart';

/// Warna untuk setiap status stok — satu sumber untuk seluruh aplikasi.
extension StockStatusColors on StockStatus {
  Color get color => switch (this) {
    StockStatus.safe => AppColors.success,
    StockStatus.low => AppColors.warning,
    StockStatus.empty => AppColors.danger,
  };

  Color get softColor => switch (this) {
    StockStatus.safe => AppColors.successSoft,
    StockStatus.low => AppColors.warningSoft,
    StockStatus.empty => AppColors.dangerSoft,
  };

  List<Color> get gaugeColors => switch (this) {
    StockStatus.safe => AppColors.gaugeSafe,
    StockStatus.low => AppColors.gaugeWarm,
    StockStatus.empty => AppColors.gaugeWarm,
  };
}

/// Pil kecil "Aman / Menipis / Habis" (DESIGN.md §6.7).
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({required this.status, super.key});

  final StockStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: status.softColor, borderRadius: BorderRadius.circular(999)),
      child: Text(status.label, style: AppTypography.micro.copyWith(color: status.color)),
    );
  }
}
