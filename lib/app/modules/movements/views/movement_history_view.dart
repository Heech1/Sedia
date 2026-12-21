import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/stock_movement.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/circle_icon_button.dart';
import '../../../widgets/movement_tile.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/search_filter_bar.dart';
import '../../../widgets/skeleton.dart';
import '../../../widgets/state_views.dart';
import '../controllers/movement_history_controller.dart';
import '../widgets/history_filter_sheet.dart';

class MovementHistoryView extends GetView<MovementHistoryController> {
  const MovementHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: PageHeader(
                title: 'Riwayat',
                subtitle: 'Semua barang masuk dan keluar',
                trailing: CircleIconButton(
                  icon: LucideIcons.plus,
                  tooltip: 'Catat stok',
                  onPressed: controller.recordNew,
                  size: 44,
                  iconSize: 20,
                  background: AppColors.primary,
                  foreground: Colors.white,
                ),
              ),
            ),
            SliverToBoxAdapter(child: _SearchAndFilter(controller: controller)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
            SliverToBoxAdapter(
              child: controller.obx(
                (groups) => Padding(
                  padding: AppSpacing.screen,
                  child: Column(
                    children: [
                      for (final (index, group) in groups!.indexed)
                        FadeInSlide(
                          index: index,
                          child: _DayGroup(group: group, controller: controller),
                        ),
                    ],
                  ),
                ),
                onLoading: const SkeletonList(),
                onEmpty: Obx(
                  () => controller.isFiltered
                      ? EmptyState(
                          icon: LucideIcons.searchX,
                          title: 'Tidak ada yang cocok',
                          message: 'Coba kata kunci lain atau ubah filter.',
                          actionLabel: 'Hapus pencarian & filter',
                          onAction: controller.resetAll,
                        )
                      : EmptyState(
                          icon: LucideIcons.history,
                          title: 'Belum ada riwayat',
                          message: 'Catatan barang masuk dan keluar pada periode ini akan muncul di sini.',
                          actionLabel: 'Catat stok',
                          actionIcon: LucideIcons.plus,
                          onAction: controller.recordNew,
                        ),
                ),
                onError: (message) => ErrorState(message: message ?? '', onRetry: controller.load),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.bottomNavClearance)),
          ],
        ),
      ),
    );
  }
}

/// Kolom pencarian (nama/barcode/scan) + tombol filter + ringkasan filter aktif.
class _SearchAndFilter extends StatelessWidget {
  const _SearchAndFilter({required this.controller});

  final MovementHistoryController controller;

  Future<void> _openFilter() async {
    final result = await HistoryFilterSheet.show(
      initial: controller.filter.value,
      categories: controller.categories,
    );
    if (result != null) controller.applyFilter(result);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SearchFilterBar(
        searchController: controller.searchController,
        onSearchChanged: controller.onSearchChanged,
        hint: 'Cari barang atau barcode',
        onScan: controller.scanToSearch,
        onFilterTap: _openFilter,
        activeFilterCount: controller.filter.value.activeCount,
        summary: controller.filterSummary,
        onReset: controller.isFiltered ? controller.resetAll : null,
      ),
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({required this.group, required this.controller});

  final MovementDayGroup group;
  final MovementHistoryController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(Formatters.dayHeader(group.day), style: AppTypography.title),
                const Spacer(),
                Text('${group.items.length} catatan', style: AppTypography.caption),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            for (final m in group.items) MovementTile(movement: m, onTap: () => _showDetail(m)),
          ],
        ),
      ),
    );
  }

  void _showDetail(StockMovement m) {
    AppBottomSheet.show<void>(
      title: 'Detail mutasi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MovementTile(movement: m),
          const Divider(height: AppSpacing.lg),
          _DetailRow(label: 'Jenis', value: m.type.label),
          _DetailRow(label: 'Alasan', value: m.reason.label),
          _DetailRow(label: 'Jumlah', value: '${Formatters.quantity(m.quantity)} ${m.unit}'),
          _DetailRow(
            label: 'Stok',
            value: '${Formatters.quantity(m.stockBefore)} → ${Formatters.quantity(m.stockAfter)} ${m.unit}',
          ),
          _DetailRow(label: 'Waktu', value: Formatters.dateTime(m.createdAt)),
          if (m.note != null && m.note!.isNotEmpty) _DetailRow(label: 'Catatan', value: m.note!),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Lihat barang',
            variant: AppButtonVariant.secondary,
            onPressed: () {
              Get.back<void>();
              controller.openProduct(m);
            },
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: Text(label, style: AppTypography.caption)),
          Expanded(
            child: Text(value, style: AppTypography.bodyStrong, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
