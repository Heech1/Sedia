import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Dekorasi field standar, dipakai juga oleh field lain (dropdown, dll).
InputDecoration appInputDecoration({
  String? hint,
  IconData? prefixIcon,
  String? prefixText,
  Widget? suffix,
  String? errorText,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: AppRadius.mdAll,
    borderSide: BorderSide(color: color, width: width),
  );
  return InputDecoration(
    hintText: hint,
    errorText: errorText,
    hintStyle: AppTypography.body.copyWith(color: AppColors.textTertiary),
    prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20, color: AppColors.textTertiary),
    prefixText: prefixText,
    prefixStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
    suffixIcon: suffix,
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 16),
    border: border(AppColors.border),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(AppColors.primary, 1.5),
    errorBorder: border(AppColors.danger),
    focusedErrorBorder: border(AppColors.danger, 1.5),
    disabledBorder: border(AppColors.border),
    errorStyle: AppTypography.caption.copyWith(color: AppColors.danger),
    errorMaxLines: 2,
  );
}

/// Field teks berlabel (DESIGN.md §6.12). [isPassword] menambahkan tombol
/// tampilkan/sembunyikan kata sandi.
class AppTextField extends StatefulWidget {
  const AppTextField({
    this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.prefixIcon,
    this.prefixText,
    this.suffix,
    this.isPassword = false,
    this.inputFormatters,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  final String? label;
  final TextEditingController? controller;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final IconData? prefixIcon;
  final String? prefixText;
  final Widget? suffix;
  final bool isPassword;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool enabled;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final suffix = widget.isPassword
        ? IconButton(
            tooltip: _obscured ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
            icon: Icon(
              _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
              size: 20,
              color: AppColors.textTertiary,
            ),
            onPressed: () => setState(() => _obscured = !_obscured),
          )
        : widget.suffix;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: AppTypography.label),
          const SizedBox(height: AppSpacing.xs),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: widget.isPassword && _obscured,
          inputFormatters: widget.inputFormatters,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          autofillHints: widget.autofillHints,
          textCapitalization: widget.textCapitalization,
          enabled: widget.enabled,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppTypography.body,
          decoration: appInputDecoration(
            hint: widget.hint,
            prefixIcon: widget.prefixIcon,
            prefixText: widget.prefixText,
            suffix: suffix,
          ),
        ),
      ],
    );
  }
}

/// Kolom pencarian berbentuk pil dengan tombol hapus.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.controller,
    required this.onChanged,
    this.hint = 'Cari nama atau barcode',
    this.trailing,
    this.autofocus = false,
    this.onScan,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final Widget? trailing;
  final bool autofocus;

  /// Kalau diisi, muncul tombol scan barcode di ujung kanan kolom pencarian.
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return Container(
          height: 50,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.fullAll,
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.md),
              const Icon(LucideIcons.search, size: 20, color: AppColors.textTertiary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  autofocus: autofocus,
                  textInputAction: TextInputAction.search,
                  style: AppTypography.body,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTypography.body.copyWith(color: AppColors.textTertiary),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (value.text.isNotEmpty)
                IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textSecondary),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
              if (onScan != null)
                IconButton(
                  tooltip: 'Scan barcode',
                  icon: const Icon(LucideIcons.scanBarcode, size: 20, color: AppColors.primary),
                  onPressed: onScan,
                ),
              ?trailing,
              const SizedBox(width: AppSpacing.xxs),
            ],
          ),
        );
      },
    );
  }
}
