import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_chip.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/circle_icon_button.dart';
import '../../../widgets/movement_tile.dart';
import '../../../widgets/product_thumb.dart';
import '../../../widgets/quantity_stepper.dart';
import '../controllers/movement_form_controller.dart';
import '../widgets/product_picker_sheet.dart';

class MovementFormView extends GetView<MovementFormController> {
  const MovementFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: Center(
            child: CircleIconButton(
              icon: LucideIcons.x,
              onPressed: Get.back<void>,
              tooltip: 'Tutup',
              size: 40,
              background: AppColors.surface,
            ),
          ),
        ),
        title: const Text('Catat stok'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
        children: [
          _TypeSegment(controller: controller),
          const SizedBox(height: AppSpacing.md),
          _ProductField(controller: controller),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(() => Text(controller.quantityLabel, style: AppTypography.title)),
                const SizedBox(height: AppSpacing.sm),
                Obx(
                  () => QuantityStepper(
                    controller: controller.quantityController,
                    onChanged: controller.onQuantityChanged,
                    unit: controller.product.value?.unit,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Preview(controller: controller),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Alasan', style: AppTypography.title),
                const SizedBox(height: AppSpacing.sm),
                Obx(
                  () => Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final reason in controller.reasons)
                        AppChip(
                          label: reason.label,
                          selected: controller.reason.value == reason,
                          onTap: () => controller.setReason(reason),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Catatan (opsional)',
                  controller: controller.noteController,
                  hint: 'Contoh: dari agen Pak Darto',
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.sm + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Obx(
            () => AppButton(
              label: 'Simpan ${controller.type.value.label.toLowerCase()}',
              isLoading: controller.isSaving.value,
              onPressed: controller.save,
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented control Masuk / Keluar / Koreksi (hitung ulang stok fisik).
class _TypeSegment extends StatelessWidget {
  const _TypeSegment({required this.controller});

  final MovementFormController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: Obx(
        () => Row(
          children: [
            for (final type in MovementFormController.types)
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.setType(type),
                  child: AnimatedContainer(
                    duration: AppDurations.fast,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: controller.type.value == type ? type.color : Colors.transparent,
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          type.icon,
                          size: 16,
                          color: controller.type.value == type ? Colors.white : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          type.label,
                          style: AppTypography.label.copyWith(
                            color: controller.type.value == type ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductField extends StatelessWidget {
  const _ProductField({required this.controller});

  final MovementFormController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final p = controller.product.value;
      final error = controller.productError.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            onTap: () async {
              final picked = await ProductPickerSheet.show(
                search: controller.searchProducts,
                findByBarcode: controller.findByBarcode,
              );
              if (picked != null) controller.selectProduct(picked);
            },
            child: Row(
              children: [
                if (p == null)
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: const Icon(LucideIcons.package, color: AppColors.primary),
                  )
                else
                  ProductThumb(imageBase64: p.imageBase64, size: 48),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p?.name ?? 'Pilih barang',
                        style: AppTypography.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p == null
                            ? 'Ketuk untuk cari, atau scan barcode'
                            : 'Stok sekarang ${Formatters.quantity(p.stock)} ${p.unit}',
                        style: AppTypography.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                CircleIconButton(
                  icon: LucideIcons.scanBarcode,
                  tooltip: 'Scan barcode barang',
                  onPressed: controller.scanProduct,
                  size: 44,
                  iconSize: 20,
                  background: AppColors.primarySoft,
                  foreground: AppColors.primary,
                ),
              ],
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md, top: 6),
              child: Text(error, style: AppTypography.caption.copyWith(color: AppColors.danger)),
            ),
        ],
      );
    });
  }
}

/// Pratinjau "stok sebelum → sesudah" agar pengguna yakin sebelum simpan.
class _Preview extends StatelessWidget {
  const _Preview({required this.controller});

  final MovementFormController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final p = controller.product.value;
      // Baca nilai reaktif agar Obx terdaftar walau produk belum dipilih.
      controller.quantity.value;
      controller.type.value;
      if (p == null) return const SizedBox.shrink();

      final error = controller.previewError;
      if (error != null) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: const BoxDecoration(color: AppColors.dangerSoft, borderRadius: AppRadius.mdAll),
          child: Row(
            children: [
              const Icon(LucideIcons.triangleAlert, size: 18, color: AppColors.danger),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(error, style: AppTypography.caption.copyWith(color: AppColors.danger)),
              ),
            ],
          ),
        );
      }

      final calc = controller.preview!;
      return Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: const BoxDecoration(color: AppColors.surfaceMuted, borderRadius: AppRadius.mdAll),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _PreviewValue(label: 'Sebelum', value: '${Formatters.quantity(calc.before)} ${p.unit}'),
            Icon(LucideIcons.arrowRight, size: 18, color: controller.type.value.color),
            _PreviewValue(
              label: 'Sesudah',
              value: '${Formatters.quantity(calc.after)} ${p.unit}',
              color: controller.type.value.color,
            ),
          ],
        ),
      );
    });
  }
}

class _PreviewValue extends StatelessWidget {
  const _PreviewValue({required this.label, required this.value, this.color = AppColors.textPrimary});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTypography.micro),
        const SizedBox(height: 2),
        Text(value, style: AppTypography.title.copyWith(color: color)),
      ],
    );
  }
}
