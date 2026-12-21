import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/category_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/product_category.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/app_feedback.dart';

/// Bottom sheet pemilihan kategori, dengan pintasan ke halaman Kategori.
abstract final class CategoryPicker {
  static Future<ProductCategory?> show({required List<ProductCategory> categories, String? selectedId}) {
    return AppBottomSheet.show<ProductCategory>(
      title: 'Pilih kategori',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final category in categories)
            _CategoryOption(
              category: category,
              selected: category.id == selectedId,
              onTap: () => Get.back(result: category),
            ),
          const SizedBox(height: AppSpacing.xs),
          TextButton.icon(
            onPressed: () {
              Get.back<void>();
              Get.toNamed<void>(Routes.categories);
            },
            icon: const Icon(LucideIcons.slidersHorizontal, size: 18),
            label: const Text('Kelola kategori'),
          ),
        ],
      ),
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption({required this.category, required this.selected, required this.onTap});

  final ProductCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = AppColors.categoryColors(category.colorIndex);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.mdAll),
        child: Icon(CategoryIcons.of(category.iconKey), size: 20, color: fg),
      ),
      title: Text(category.name, style: AppTypography.bodyStrong),
      trailing: selected ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
    );
  }
}
