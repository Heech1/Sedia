import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'app_text_field.dart';

/// Kolom form yang membuka pemilih (bottom sheet) saat diketuk.
///
/// Tampilannya sama dengan [AppTextField] (label di atas, kotak isian),
/// ditambah ikon nilai dan panah ke bawah. Dipakai untuk kategori dan satuan.
class PickerField extends StatelessWidget {
  const PickerField({
    required this.label,
    required this.onTap,
    this.value,
    this.icon,
    this.hint,
    this.errorText,
    super.key,
  });

  final String label;
  final String? value;
  final IconData? icon;
  final String? hint;
  final String? errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          borderRadius: AppRadius.mdAll,
          onTap: onTap,
          child: InputDecorator(
            decoration: appInputDecoration(
              hint: hint,
              errorText: errorText,
              suffix: const Icon(LucideIcons.chevronDown, size: 18),
            ),
            isEmpty: value == null,
            child: value == null
                ? null
                : Row(
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Expanded(
                        child: Text(value!, style: AppTypography.body, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
