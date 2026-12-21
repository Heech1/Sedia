import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/product.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/circle_icon_button.dart';
import '../../../widgets/movement_tile.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/product_thumb.dart';
import '../../../widgets/section_card.dart';
import '../../../widgets/segmented_gauge.dart';
import '../../../widgets/skeleton.dart';
import '../../../widgets/state_views.dart';
import '../../../widgets/stock_status_badge.dart';
import '../controllers/product_detail_controller.dart';

enum _MenuAction { edit, adjust, delete }

class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: Center(
            child: CircleIconButton(
              icon: LucideIcons.arrowLeft,
              onPressed: Get.back<void>,
              tooltip: 'Kembali',
              size: 40,
              background: AppColors.surface,
            ),
          ),
        ),
        title: const Text('Detail barang'),
        actions: [
          controller.obx(
            (_) => _MoreMenu(controller: controller),
            onLoading: const SizedBox.shrink(),
            onEmpty: const SizedBox.shrink(),
            onError: (_) => const SizedBox.shrink(),
          ),
          const SizedBox(width: AppSpacing.xxs),
        ],
      ),
      body: controller.obx(
        (product) => _Body(controller: controller, product: product!),
        onLoading: const SkeletonList(count: 4),
        onEmpty: Obx(() {
          final count = controller.leftoverHistoryCount.value;
          return EmptyState(
            icon: LucideIcons.packageX,
            title: 'Barang sudah dihapus',
            message: count == 0
                ? 'Barang ini tidak ada lagi di daftar barang.'
                : 'Barang ini tidak ada lagi di daftar, tetapi $count catatan riwayatnya masih tersimpan.',
            actionLabel: count == 0 ? null : 'Hapus riwayatnya',
            actionIcon: LucideIcons.trash2,
            onAction: count == 0 ? null : controller.deleteLeftoverHistory,
          );
        }),
        onError: (message) =>
            ErrorState(title: 'Barang tidak tersedia', message: message ?? '', onRetry: controller.load),
      ),
      bottomNavigationBar: controller.obx(
        (product) => _ActionBar(controller: controller),
        onLoading: const SizedBox.shrink(),
        onEmpty: const SizedBox.shrink(),
        onError: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

/// Menu ⋮: ubah, koreksi stok, hapus. Hanya tampil bila barang masih ada.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.controller});

  final ProductDetailController controller;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_MenuAction>(
      tooltip: 'Menu lainnya',
      icon: const Icon(LucideIcons.ellipsisVertical),
      onSelected: (action) => switch (action) {
        _MenuAction.edit => controller.edit(),
        _MenuAction.adjust => controller.recordMovement(MovementType.adjust),
        _MenuAction.delete => controller.delete(),
      },
      itemBuilder: (_) => [
        _menuItem(_MenuAction.edit, LucideIcons.pencil, 'Ubah data barang'),
        _menuItem(_MenuAction.adjust, LucideIcons.scale, 'Koreksi stok'),
        _menuItem(_MenuAction.delete, LucideIcons.trash2, 'Hapus barang', danger: true),
      ],
    );
  }

  PopupMenuItem<_MenuAction> _menuItem(
    _MenuAction value,
    IconData icon,
    String label, {
    bool danger = false,
  }) {
    final color = danger ? AppColors.danger : AppColors.textPrimary;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: AppTypography.body.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.controller, required this.product});

  final ProductDetailController controller;
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        FadeInSlide(
          child: Row(
            children: [
              Obx(
                () => ProductThumb(
                  imageBase64: p.imageBase64,
                  category: controller.category.value,
                  size: 72,
                  cacheKey: '${p.id}_${p.updatedAt.millisecondsSinceEpoch}',
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: AppTypography.headline.copyWith(fontSize: 21)),
                    const SizedBox(height: 2),
                    Obx(
                      () => Text(
                        [controller.category.value?.name, p.barcode].whereType<String>().join(' · '),
                        style: AppTypography.caption,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    StockStatusBadge(status: p.status),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FadeInSlide(
          index: 1,
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Stok saat ini', style: AppTypography.caption),
                const SizedBox(height: AppSpacing.xxs),
                Text.rich(
                  TextSpan(
                    text: Formatters.quantity(p.stock),
                    style: AppTypography.display.copyWith(
                      color: p.status == StockStatus.safe ? AppColors.textPrimary : p.status.color,
                    ),
                    children: [
                      TextSpan(
                        text: '  ${p.unit}',
                        style: AppTypography.subtitle.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SegmentedGauge(
                  value: p.stockLevel,
                  colors: p.status.gaugeColors,
                  showPercent: false,
                  labels: ('Habis', 'Minimum ${Formatters.quantity(p.minStock)}', 'Aman'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FadeInSlide(
          index: 2,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 2.1,
            children: [
              _InfoTile(label: 'Harga beli', value: Formatters.currency(p.buyPrice)),
              _InfoTile(label: 'Harga jual', value: Formatters.currency(p.sellPrice)),
              _InfoTile(
                label: 'Untung per ${p.unit}',
                value: Formatters.currency(p.margin),
                valueColor: p.margin < 0 ? AppColors.danger : AppColors.success,
              ),
              _InfoTile(label: 'Nilai stok', value: Formatters.compactCurrency(p.stockValue)),
            ],
          ),
        ),
        if (p.note != null && p.note!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(LucideIcons.stickyNote, size: 18, color: AppColors.textTertiary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(p.note!, style: AppTypography.body)),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        FadeInSlide(
          index: 3,
          child: SectionCard(
            title: 'Riwayat mutasi',
            subtitle: '10 catatan terakhir',
            child: Obx(
              () => controller.recentMovements.isEmpty
                  ? const Text('Belum ada mutasi untuk barang ini.', style: AppTypography.caption)
                  : Column(
                      children: [
                        for (final m in controller.recentMovements)
                          MovementTile(movement: m, showProduct: false),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.lg,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppTypography.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.controller});

  final ProductDetailController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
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
      ),
    );
  }
}
