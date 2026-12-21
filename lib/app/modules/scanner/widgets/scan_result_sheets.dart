import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/enums.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/product_thumb.dart';
import '../../../widgets/stock_status_badge.dart';
import '../controllers/scanner_controller.dart';

/// Panel bawah: barang ditemukan.
class FoundProductSheet extends StatelessWidget {
  const FoundProductSheet({required this.controller, super.key});

  final ScannerController controller;

  @override
  Widget build(BuildContext context) {
    final product = controller.found.value!;
    return _ResultPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: controller.openDetail,
            borderRadius: AppRadius.mdAll,
            child: Row(
              children: [
                ProductThumb(imageBase64: product.imageBase64, size: 52),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: AppTypography.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Stok ${Formatters.quantity(product.stock)} ${product.unit}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                StockStatusBadge(status: product.status),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Keluar',
                  icon: LucideIcons.minus,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => controller.recordMovement(MovementType.stockOut),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Masuk',
                  icon: LucideIcons.plus,
                  onPressed: () => controller.recordMovement(MovementType.stockIn),
                ),
              ),
            ],
          ),
          TextButton(onPressed: controller.resume, child: const Text('Scan barang lain')),
        ],
      ),
    );
  }
}

/// Panel bawah: barcode belum terdaftar.
class UnknownCodeSheet extends StatelessWidget {
  const UnknownCodeSheet({required this.controller, super.key});

  final ScannerController controller;

  @override
  Widget build(BuildContext context) {
    return _ResultPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(color: AppColors.warningSoft, borderRadius: AppRadius.mdAll),
                child: const Icon(LucideIcons.packageOpen, color: AppColors.warning),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Barang belum terdaftar', style: AppTypography.title),
                    const SizedBox(height: 2),
                    Text('Kode ${controller.unknownCode.value}', style: AppTypography.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Tambah sebagai barang baru',
            icon: LucideIcons.packagePlus,
            onPressed: controller.addNewProduct,
          ),
          TextButton(onPressed: controller.resume, child: const Text('Scan ulang')),
        ],
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Transform.translate(offset: Offset(0, 80 * t), child: child),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(AppSpacing.sm),
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.xxl)),
            boxShadow: AppShadows.floating,
          ),
          child: SafeArea(top: false, child: child),
        ),
      ),
    );
  }
}
