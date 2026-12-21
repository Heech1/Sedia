import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/category_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/report_models.dart';
import '../../../widgets/movement_tile.dart';
import '../../../widgets/pressable_scale.dart';
import '../../../widgets/product_thumb.dart';
import '../../../widgets/section_card.dart';
import '../../../widgets/stock_status_bar.dart';
import '../../../widgets/stock_status_badge.dart';
import '../controllers/dashboard_controller.dart';

export '../../../widgets/period_pill.dart';

/// Tombol aksi cepat bulat dengan label di bawahnya.
class QuickActionButton extends StatelessWidget {
  const QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: primary ? AppColors.primary : AppColors.surface,
                    borderRadius: AppRadius.lgAll,
                    boxShadow: AppShadows.card,
                  ),
                  child: Icon(icon, size: 22, color: primary ? Colors.white : AppColors.primary),
                ),
                const SizedBox(height: 6),
                Text(label, style: AppTypography.caption.copyWith(color: AppColors.textPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu "Perlu dikulak": barang menipis/habis.
class RestockSection extends StatelessWidget {
  const RestockSection({required this.controller, required this.data, super.key});

  final DashboardController controller;
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Perlu dikulak',
      subtitle: data.restock.isEmpty
          ? null
          : '${data.summary.lowCount + data.summary.emptyCount} barang di bawah stok minimum',
      onMore: controller.openRestock,
      moreTooltip: 'Buka daftar kulakan',
      child: data.restock.isEmpty
          ? const _AllGood()
          : Column(
              children: [
                const TableHeaderRow(labels: ['Barang', 'Stok', 'Minimum'], flexes: [5, 2, 2]),
                for (final product in data.restock)
                  InkWell(
                    onTap: () => controller.openProduct(product.id),
                    borderRadius: AppRadius.smAll,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Row(
                              children: [
                                ProductThumb(
                                  imageBase64: product.imageBase64,
                                  category: controller.categoryOf(product.categoryId),
                                  size: 32,
                                  cacheKey: '${product.id}_${product.updatedAt.millisecondsSinceEpoch}',
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${Formatters.quantity(product.stock)} ${product.unit}',
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyStrong.copyWith(color: product.status.color),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${Formatters.quantity(product.minStock)} ${product.unit}',
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _AllGood extends StatelessWidget {
  const _AllGood();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(color: AppColors.successSoft, borderRadius: AppRadius.mdAll),
      child: Row(
        children: [
          const Icon(LucideIcons.circleCheck, color: AppColors.success, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Semua stok aman. Belum ada yang perlu dikulak.',
              style: AppTypography.body.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu "Paling laku" (barang terjual terbanyak).
class TopSoldSection extends StatelessWidget {
  const TopSoldSection({
    required this.items,
    required this.onTapItem,
    this.period = '7 hari terakhir',
    super.key,
  });

  final List<TopProduct> items;
  final ValueChanged<String> onTapItem;

  /// Keterangan periode, mengikuti pilihan 7/30 hari di Laporan.
  final String period;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Paling laku',
      subtitle: period,
      child: Column(
        children: [
          const TableHeaderRow(labels: ['Barang', 'Terjual']),
          for (final (index, item) in items.indexed)
            InkWell(
              onTap: () => onTapItem(item.productId),
              borderRadius: AppRadius.smAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index == 0 ? AppColors.primary : AppColors.surfaceMuted,
                        borderRadius: AppRadius.smAll,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: AppTypography.label.copyWith(
                          color: index == 0 ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        item.name,
                        style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${Formatters.quantity(item.quantity)} ${item.unit}',
                      style: AppTypography.bodyStrong,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kartu "Status stok per kategori": porsi barang aman, menipis, dan habis
/// di tiap kategori, supaya pemilik tahu kategori mana yang perlu dikulak.
class CategoryHealthSection extends StatelessWidget {
  const CategoryHealthSection({required this.items, super.key});

  final List<CategoryHealth> items;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Status stok per kategori',
      subtitle: 'Barang aman, menipis, dan habis di tiap kategori',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StockStatusLegend(),
          const SizedBox(height: AppSpacing.sm),
          for (final (index, item) in items.take(5).indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.md),
            _CategoryStatusRow(item: item),
          ],
        ],
      ),
    );
  }
}

class _CategoryStatusRow extends StatelessWidget {
  const _CategoryStatusRow({required this.item});

  final CategoryHealth item;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = AppColors.categoryColors(item.category.colorIndex);
    final attention = item.attentionProducts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: bg, borderRadius: AppRadius.smAll),
              child: Icon(CategoryIcons.of(item.category.iconKey), size: 15, color: fg),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                item.category.name,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              attention == 0 ? 'Semua aman' : '$attention dari ${item.totalProducts} perlu dikulak',
              style: AppTypography.caption.copyWith(
                color: attention == 0 ? AppColors.success : AppColors.textSecondary,
                fontWeight: attention == 0 ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        StockStatusBar(safe: item.safeProducts, low: item.lowProducts, empty: item.emptyProducts),
      ],
    );
  }
}

/// Kartu "Aktivitas terbaru" (5 mutasi terakhir).
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({required this.controller, required this.data, super.key});

  final DashboardController controller;
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Aktivitas terbaru',
      onMore: controller.openHistory,
      moreTooltip: 'Buka riwayat',
      child: data.recent.isEmpty
          ? const Text('Belum ada barang masuk atau keluar.', style: AppTypography.caption)
          : Column(
              children: [
                for (final movement in data.recent)
                  MovementTile(movement: movement, onTap: () => controller.openProduct(movement.productId)),
              ],
            ),
    );
  }
}
