import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_text_field.dart';

/// Bottom sheet pemilihan satuan. Selain satuan bawaan, pengguna bisa
/// mengetik satuan sendiri (mis. "ikat"); satuan itu tersimpan di barang
/// dan otomatis muncul di daftar ini untuk barang berikutnya.
class UnitPicker extends StatefulWidget {
  const UnitPicker({required this.options, required this.selected, super.key});

  final List<String> options;
  final String selected;

  static const int maxLength = 15;

  static Future<String?> show({required List<String> options, required String selected}) {
    return AppBottomSheet.show<String>(
      title: 'Pilih satuan',
      child: UnitPicker(options: options, selected: selected),
    );
  }

  /// Rapikan satuan ketikan pengguna: huruf kecil, spasi tunggal.
  static String normalize(String input) => input.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  @override
  State<UnitPicker> createState() => _UnitPickerState();
}

class _UnitPickerState extends State<UnitPicker> {
  final _customController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _useCustom() {
    final unit = UnitPicker.normalize(_customController.text);
    if (unit.isEmpty) {
      setState(() => _error = 'Ketik nama satuannya dulu');
      return;
    }
    if (unit.length > UnitPicker.maxLength) {
      setState(() => _error = 'Maksimal ${UnitPicker.maxLength} huruf');
      return;
    }
    Get.back(result: unit);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final unit in widget.options)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: VisualDensity.compact,
            onTap: () => Get.back(result: unit),
            leading: Icon(
              unit == widget.selected ? LucideIcons.circleCheck : LucideIcons.circle,
              size: 20,
              color: unit == widget.selected ? AppColors.primary : AppColors.textTertiary,
            ),
            title: Text(
              unit,
              style: unit == widget.selected
                  ? AppTypography.bodyStrong.copyWith(color: AppColors.primary)
                  : AppTypography.body,
            ),
          ),
        const Divider(height: AppSpacing.lg),
        const Text('Satuan lain', style: AppTypography.label),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _customController,
                textInputAction: TextInputAction.done,
                maxLength: UnitPicker.maxLength,
                onSubmitted: (_) => _useCustom(),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: appInputDecoration(
                  hint: 'Mis. ikat, lusin, bal',
                  errorText: _error,
                ).copyWith(counterText: ''),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppButton(label: 'Pakai', expanded: false, onPressed: _useCustom),
          ],
        ),
      ],
    );
  }
}
