import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/category_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/product_category.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_text_field.dart';

/// Nilai yang diisi di form kategori.
typedef CategoryFormResult = ({String name, String iconKey, int colorIndex});

/// Bottom sheet tambah/ubah kategori: nama, ikon, dan warna.
abstract final class CategoryFormSheet {
  /// [existing] dipakai untuk menolak nama kembar langsung di form,
  /// sehingga isian tidak hilang (repository tetap memeriksa ulang).
  static Future<CategoryFormResult?> show({
    required List<ProductCategory> existing,
    ProductCategory? category,
    int initialColorIndex = 0,
  }) {
    final takenNames = {
      for (final c in existing)
        if (c.id != category?.id) c.name.trim().toLowerCase(),
    };
    return AppBottomSheet.show<CategoryFormResult>(
      title: category == null ? 'Kategori baru' : 'Ubah kategori',
      child: _CategoryForm(category: category, initialColorIndex: initialColorIndex, takenNames: takenNames),
    );
  }
}

class _CategoryForm extends StatefulWidget {
  const _CategoryForm({required this.category, required this.initialColorIndex, required this.takenNames});

  final ProductCategory? category;
  final int initialColorIndex;
  final Set<String> takenNames;

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.category?.name ?? '');
  late String _iconKey = widget.category?.iconKey ?? CategoryIcons.all.keys.first;
  late int _colorIndex =
      (widget.category?.colorIndex ?? widget.initialColorIndex) % AppColors.categoryPalette.length;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Get.back<CategoryFormResult>(
      result: (name: _nameController.text.trim(), iconKey: _iconKey, colorIndex: _colorIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = AppColors.categoryColors(_colorIndex);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AnimatedContainer(
                duration: AppDurations.fast,
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: bg, borderRadius: AppRadius.lgAll),
                child: Icon(CategoryIcons.of(_iconKey), color: fg, size: 30),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nama kategori',
              controller: _nameController,
              hint: 'Contoh: Bumbu dapur',
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  Validators.name(v, field: 'Nama kategori', max: 30) ??
                  (widget.takenNames.contains(v!.trim().toLowerCase()) ? 'Nama kategori sudah ada' : null),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Ikon', style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final entry in CategoryIcons.all.entries)
                  _SelectableBox(
                    selected: entry.key == _iconKey,
                    onTap: () => setState(() => _iconKey = entry.key),
                    child: Icon(
                      entry.value,
                      size: 20,
                      color: entry.key == _iconKey ? fg : AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Warna', style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final (index, (color, soft)) in AppColors.categoryPalette.indexed)
                  _SelectableBox(
                    selected: index == _colorIndex,
                    background: soft,
                    onTap: () => setState(() => _colorIndex = index),
                    child: index == _colorIndex
                        ? Icon(LucideIcons.check, size: 18, color: color)
                        : Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: widget.category == null ? 'Tambah kategori' : 'Simpan', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

class _SelectableBox extends StatelessWidget {
  const _SelectableBox({
    required this.selected,
    required this.onTap,
    required this.child,
    this.background = AppColors.surfaceMuted,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: selected ? AppColors.primary : Colors.transparent, width: 2),
        ),
        child: child,
      ),
    );
  }
}
