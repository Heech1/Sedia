import 'package:flutter/material.dart';

import '../../../data/models/enums.dart';
import '../../../data/models/product_category.dart';
import '../../../widgets/app_chip.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/search_filter_bar.dart';
import '../../../widgets/stock_status_badge.dart';
import '../controllers/product_list_controller.dart';

/// Isi bottom sheet filter Barang. Pilihan baru berlaku setelah "Terapkan".
class ProductFilterSheet extends StatefulWidget {
  const ProductFilterSheet({required this.initial, required this.categories, super.key});

  final ProductFilter initial;
  final List<ProductCategory> categories;

  /// Membuka sheet; hasilnya null kalau ditutup tanpa menekan "Terapkan".
  static Future<ProductFilter?> show({
    required ProductFilter initial,
    required List<ProductCategory> categories,
  }) {
    return AppBottomSheet.show<ProductFilter>(
      title: 'Filter barang',
      child: ProductFilterSheet(initial: initial, categories: categories),
    );
  }

  @override
  State<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<ProductFilterSheet> {
  late ProductFilter _draft = widget.initial;

  void _update(ProductFilter value) => setState(() => _draft = value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FilterSection(
          title: 'Urutkan',
          children: [
            for (final sort in ProductSort.values)
              AppChip(
                label: sort.label,
                selected: _draft.sort == sort,
                onTap: () => _update(_draft.copyWith(sort: sort)),
              ),
          ],
        ),
        FilterSection(
          title: 'Status stok',
          children: [
            AppChip(
              label: 'Semua',
              selected: _draft.status == null,
              onTap: () => _update(_draft.copyWith(status: () => null)),
            ),
            for (final status in StockStatus.values)
              AppChip(
                label: status.label,
                selected: _draft.status == status,
                selectedColor: status.color,
                onTap: () => _update(_draft.copyWith(status: () => status)),
              ),
          ],
        ),
        FilterSection(
          title: 'Kategori',
          children: [
            AppChip(
              label: 'Semua',
              selected: _draft.categoryId == null,
              onTap: () => _update(_draft.copyWith(categoryId: () => null)),
            ),
            for (final category in widget.categories)
              AppChip(
                label: category.name,
                selected: _draft.categoryId == category.id,
                onTap: () => _update(_draft.copyWith(categoryId: () => category.id)),
              ),
          ],
        ),
        FilterSheetActions<ProductFilter>(
          onReset: () => _update(const ProductFilter()),
          result: () => _draft,
        ),
      ],
    );
  }
}
