import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/offline_banner.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/product_tile.dart';
import '../../../widgets/search_filter_bar.dart';
import '../../../widgets/skeleton.dart';
import '../../../widgets/state_views.dart';
import '../controllers/product_list_controller.dart';
import '../widgets/product_filter_sheet.dart';

class ProductListView extends GetView<ProductListController> {
  const ProductListView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.refreshData,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Obx(
                    () => PageHeader(
                      title: 'Barang',
                      subtitle: '${controller.totalCount.value} barang tercatat',
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: OfflineBanner()),
                SliverToBoxAdapter(child: _SearchAndFilter(controller: controller)),
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
                SliverToBoxAdapter(
                  child: controller.obx(
                    (items) => Padding(
                      padding: AppSpacing.screen,
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          // Tanpa ini ListView menambah padding setinggi navigasi bawah.
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items!.length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: (_, i) => FadeInSlide(
                            index: i,
                            child: ProductTile(
                              product: items[i],
                              category: controller.categoryOf(items[i].categoryId),
                              onTap: () => controller.openDetail(items[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
                    onLoading: const SkeletonList(),
                    onEmpty: _EmptyProducts(controller: controller),
                    onError: (message) => ErrorState(message: message ?? '', onRetry: controller.load),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.bottomNavClearance + 64)),
              ],
            ),
          ),
          Positioned(
            right: AppSpacing.md,
            bottom: AppSpacing.bottomNavClearance,
            child: FloatingActionButton(
              heroTag: 'add-product',
              tooltip: 'Tambah barang',
              onPressed: controller.addProduct,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
              child: const Icon(LucideIcons.plus),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts({required this.controller});

  final ProductListController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => controller.hasActiveFilter
          ? EmptyState(
              icon: LucideIcons.searchX,
              title: 'Barang tidak ditemukan',
              message: 'Coba kata kunci lain atau hapus filter yang aktif.',
              actionLabel: 'Hapus filter',
              onAction: controller.clearFilters,
            )
          : EmptyState(
              title: 'Belum ada barang',
              message: 'Tambahkan barang dagangan pertama beserta stok awalnya.',
              actionLabel: 'Tambah barang',
              actionIcon: LucideIcons.plus,
              onAction: controller.addProduct,
            ),
    );
  }
}

/// Pencarian (nama/barcode/scan) + satu tombol filter untuk urutan, status, dan kategori.
class _SearchAndFilter extends StatelessWidget {
  const _SearchAndFilter({required this.controller});

  final ProductListController controller;

  Future<void> _openFilter() async {
    final result = await ProductFilterSheet.show(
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
        onScan: controller.scanToSearch,
        onFilterTap: _openFilter,
        activeFilterCount: controller.filter.value.activeCount,
        summary: controller.filterSummary,
        onReset: controller.query.value.isNotEmpty || controller.filter.value.activeCount > 0
            ? controller.clearFilters
            : null,
      ),
    );
  }
}
