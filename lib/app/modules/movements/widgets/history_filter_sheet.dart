import 'package:flutter/material.dart';

import '../../../data/models/product_category.dart';
import '../../../widgets/app_chip.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/movement_tile.dart';
import '../../../widgets/search_filter_bar.dart';
import '../controllers/movement_history_controller.dart';

/// Isi bottom sheet filter Riwayat. Pilihan baru berlaku setelah "Terapkan".
class HistoryFilterSheet extends StatefulWidget {
  const HistoryFilterSheet({required this.initial, required this.categories, super.key});

  final HistoryFilter initial;
  final List<ProductCategory> categories;

  /// Membuka sheet; hasilnya null kalau ditutup tanpa menekan "Terapkan".
  static Future<HistoryFilter?> show({
    required HistoryFilter initial,
    required List<ProductCategory> categories,
  }) {
    return AppBottomSheet.show<HistoryFilter>(
      title: 'Filter riwayat',
      child: HistoryFilterSheet(initial: initial, categories: categories),
    );
  }

  @override
  State<HistoryFilterSheet> createState() => _HistoryFilterSheetState();
}

class _HistoryFilterSheetState extends State<HistoryFilterSheet> {
  late HistoryFilter _draft = widget.initial;

  void _update(HistoryFilter value) => setState(() => _draft = value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FilterSection(
          title: 'Jenis',
          children: [
            for (final type in MovementHistoryController.typeOptions)
              AppChip(
                label: type?.label ?? 'Semua',
                icon: type?.icon,
                selected: _draft.type == type,
                onTap: () => _update(_draft.copyWith(type: () => type)),
              ),
          ],
        ),
        FilterSection(
          title: 'Periode',
          children: [
            for (final range in HistoryRange.values)
              AppChip(
                label: range.label,
                selected: _draft.range == range,
                onTap: () => _update(_draft.copyWith(range: range)),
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
        FilterSheetActions<HistoryFilter>(
          onReset: () => _update(const HistoryFilter()),
          result: () => _draft,
        ),
      ],
    );
  }
}
