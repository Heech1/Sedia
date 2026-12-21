import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'app_button.dart';
import 'app_text_field.dart';
import 'circle_icon_button.dart';

/// Kolom pencarian + tombol filter (dengan badge jumlah filter aktif) +
/// ringkasan filter di bawahnya. Dipakai halaman Barang dan Riwayat.
///
/// Widget ini tidak reaktif sendiri: bungkus dengan `Obx` di pemanggil.
class SearchFilterBar extends StatelessWidget {
  const SearchFilterBar({
    required this.searchController,
    required this.onSearchChanged,
    required this.onFilterTap,
    required this.activeFilterCount,
    required this.summary,
    this.hint = 'Cari nama atau barcode',
    this.onScan,
    this.onReset,
    super.key,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterTap;
  final int activeFilterCount;

  /// Ringkasan filter aktif, mis. "Nama A–Z · Menipis".
  final String summary;
  final String hint;
  final VoidCallback? onScan;

  /// Kalau diisi, tombol "Reset" muncul di ujung ringkasan.
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final active = activeFilterCount > 0;
    return Padding(
      padding: AppSpacing.screen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppSearchField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  hint: hint,
                  onScan: onScan,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Badge(
                isLabelVisible: active,
                label: Text('$activeFilterCount'),
                backgroundColor: AppColors.primary,
                offset: const Offset(-2, 2),
                child: CircleIconButton(
                  icon: LucideIcons.slidersHorizontal,
                  tooltip: 'Filter',
                  onPressed: onFilterTap,
                  size: 50,
                  iconSize: 20,
                  background: active ? AppColors.primarySoft : AppColors.surface,
                  foreground: active ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(LucideIcons.listFilter, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  summary,
                  style: AppTypography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onReset != null)
                GestureDetector(
                  onTap: onReset,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                    child: Text(
                      'Reset',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Satu bagian di sheet filter: judul + deretan chip.
class FilterSection extends StatelessWidget {
  const FilterSection({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.label),
          const SizedBox(height: AppSpacing.xs),
          Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: children),
        ],
      ),
    );
  }
}

/// Tombol "Reset" dan "Terapkan" di bawah sheet filter.
class FilterSheetActions<T> extends StatelessWidget {
  const FilterSheetActions({required this.onReset, required this.result, super.key});

  final VoidCallback onReset;

  /// Nilai filter yang dikembalikan saat "Terapkan" ditekan.
  final T Function() result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: AppButton(label: 'Reset', variant: AppButtonVariant.secondary, onPressed: onReset),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              label: 'Terapkan',
              onPressed: () => Get.back<T>(result: result()),
            ),
          ),
        ],
      ),
    );
  }
}
