import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/category_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/product_category.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/skeleton.dart';
import '../../../widgets/state_views.dart';
import '../../shared/sub_page_scaffold.dart';
import '../controllers/categories_controller.dart';

class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPageScaffold(
      title: 'Kategori',
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-category',
        onPressed: controller.add,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(LucideIcons.plus),
        label: const Text('Kategori'),
      ),
      body: controller.obx(
        (items) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
          children: [
            const Text('Kelompokkan barang agar mudah dicari dan dipantau.', style: AppTypography.caption),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: Obx(
                () => Column(
                  children: [
                    for (final (index, category) in items!.indexed) ...[
                      if (index > 0) const Divider(),
                      FadeInSlide(
                        index: index,
                        child: _CategoryRow(
                          category: category,
                          usage: controller.usageOf(category),
                          onEdit: () => controller.edit(category),
                          onDelete: () => controller.delete(category),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        onLoading: const SkeletonList(count: 5),
        onEmpty: EmptyState(
          icon: LucideIcons.tags,
          title: 'Belum ada kategori',
          message: 'Buat kategori seperti Beras, Minyak, atau Minuman.',
          actionLabel: 'Tambah kategori',
          onAction: controller.add,
        ),
        onError: (message) => ErrorState(message: message ?? '', onRetry: controller.load),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.usage,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductCategory category;
  final int usage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = AppColors.categoryColors(category.colorIndex);
    return InkWell(
      onTap: onEdit,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: bg, borderRadius: AppRadius.mdAll),
              child: Icon(CategoryIcons.of(category.iconKey), color: fg, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.name, style: AppTypography.bodyStrong),
                  Text(usage == 0 ? 'Belum ada barang' : '$usage barang', style: AppTypography.caption),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hapus ${category.name}',
              onPressed: onDelete,
              icon: const Icon(LucideIcons.trash2, size: 18, color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
