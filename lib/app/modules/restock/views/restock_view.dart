import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/product_thumb.dart';
import '../../../widgets/quantity_stepper.dart';
import '../../../widgets/skeleton.dart';
import '../../../widgets/state_views.dart';
import '../../../widgets/stock_status_badge.dart';
import '../../shared/sub_page_scaffold.dart';
import '../controllers/restock_controller.dart';

class RestockView extends GetView<RestockController> {
  const RestockView({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPageScaffold(
      title: 'Daftar kulakan',
      body: controller.obx(
        (items) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
          children: [
            const Text(
              'Barang di bawah stok minimum. Jumlah saran = 2× stok minimum dikurangi stok sekarang.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final (index, item) in items!.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: FadeInSlide(
                  index: index,
                  child: _RestockCard(item: item, controller: controller),
                ),
              ),
          ],
        ),
        onLoading: const SkeletonList(count: 4),
        onEmpty: const EmptyState(
          icon: LucideIcons.circleCheck,
          title: 'Semua stok aman',
          message: 'Belum ada barang yang perlu dikulak. Daftar ini terisi otomatis saat stok menipis.',
        ),
        onError: (message) => ErrorState(message: message ?? '', onRetry: controller.load),
      ),
      bottomBar: controller.obx(
        (_) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
            child: Obx(
              () => AppButton(
                label: 'Kirim ${controller.checkedCount.value} barang ke WhatsApp',
                icon: LucideIcons.send,
                onPressed: controller.checkedCount.value == 0 ? null : controller.sendToWhatsApp,
              ),
            ),
          ),
        ),
        onLoading: const SizedBox.shrink(),
        onEmpty: const SizedBox.shrink(),
        onError: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

class _RestockCard extends StatelessWidget {
  const _RestockCard({required this.item, required this.controller});

  final RestockItem item;
  final RestockController controller;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    return Obx(
      () => AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: item.checked.value ? 1 : 0.55,
        child: AppCard(
          child: Column(
            children: [
              Row(
                children: [
                  Checkbox(value: item.checked.value, onChanged: (_) => controller.toggle(item)),
                  ProductThumb(imageBase64: p.imageBase64),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: InkWell(
                      onTap: () => controller.openProduct(p),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: AppTypography.bodyStrong,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Sisa ${Formatters.quantity(p.stock)} · min ${Formatters.quantity(p.minStock)} ${p.unit}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ),
                  StockStatusBadge(status: p.status),
                ],
              ),
              if (item.checked.value) ...[
                const SizedBox(height: AppSpacing.sm),
                // Label di kiri, stepper di kanan agar seimbang.
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.xxs,
                    AppSpacing.xxs,
                    AppSpacing.xxs,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'Jumlah beli',
                            style: AppTypography.label,
                            children: [TextSpan(text: ' (${p.unit})', style: AppTypography.caption)],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      QuantityStepper(
                        controller: item.quantityController,
                        onChanged: (v) => item.quantity.value = v,
                        unit: p.unit,
                        compact: true,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
