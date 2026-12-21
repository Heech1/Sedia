import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'app_button.dart';

/// Snackbar seragam: gelap, melayang di atas navigasi (DESIGN.md §6.15).
abstract final class AppSnackbar {
  static void success(String message) {
    HapticFeedback.lightImpact();
    _show(message, LucideIcons.circleCheck, AppColors.success);
  }

  static void error(String message) => _show(message, LucideIcons.circleAlert, AppColors.danger);

  static void info(String message) => _show(message, LucideIcons.info, AppColors.primarySoft);

  static void _show(String message, IconData icon, Color iconColor) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.showSnackbar(
      GetSnackBar(
        messageText: Text(message, style: AppTypography.body.copyWith(color: Colors.white)),
        icon: Icon(icon, color: iconColor, size: 20),
        backgroundColor: AppColors.ink,
        borderRadius: AppRadius.md,
        margin: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 96),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
        duration: const Duration(seconds: 3),
        animationDuration: AppDurations.medium,
      ),
    );
  }
}

/// Hasil [AppDialogs.confirmWithOption]: apakah pilihan tambahan dicentang.
class ConfirmChoice {
  const ConfirmChoice({required this.optionChecked});

  final bool optionChecked;
}

/// Dialog konfirmasi seragam.
abstract final class AppDialogs {
  /// Mengembalikan `true` bila dikonfirmasi.
  static Future<bool> confirm({
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Batal',
    IconData icon = LucideIcons.circleHelp,
    bool isDanger = false,
  }) async {
    final result = await Get.dialog<ConfirmChoice>(
      _ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        isDanger: isDanger,
      ),
    );
    return result != null;
  }

  /// Seperti [confirm], dengan satu kotak centang tambahan (bawaan tidak
  /// dicentang). Mengembalikan `null` bila dibatalkan.
  static Future<ConfirmChoice?> confirmWithOption({
    required String title,
    required String message,
    required String confirmLabel,
    required String optionLabel,
    String? optionHint,
    String cancelLabel = 'Batal',
    IconData icon = LucideIcons.circleHelp,
    bool isDanger = false,
  }) {
    return Get.dialog<ConfirmChoice>(
      _ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        isDanger: isDanger,
        optionLabel: optionLabel,
        optionHint: optionHint,
      ),
    );
  }
}

class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
    required this.isDanger,
    this.optionLabel,
    this.optionHint,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final bool isDanger;
  final String? optionLabel;
  final String? optionHint;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isDanger ? AppColors.danger : AppColors.primary;
    final soft = widget.isDanger ? AppColors.dangerSoft : AppColors.primarySoft;
    final optionLabel = widget.optionLabel;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
              child: Icon(widget.icon, color: color, size: 26),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(widget.title, style: AppTypography.title, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.message,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (optionLabel != null) ...[
              const SizedBox(height: AppSpacing.md),
              _OptionTile(
                label: optionLabel,
                hint: widget.optionHint,
                checked: _checked,
                activeColor: color,
                onChanged: (value) => setState(() => _checked = value),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: widget.cancelLabel,
                    variant: AppButtonVariant.secondary,
                    height: 48,
                    onPressed: () => Get.back<void>(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: widget.confirmLabel,
                    variant: widget.isDanger ? AppButtonVariant.danger : AppButtonVariant.primary,
                    height: 48,
                    onPressed: () => Get.back(result: ConfirmChoice(optionChecked: _checked)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.checked,
    required this.activeColor,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final bool checked;
  final Color activeColor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => onChanged(!checked),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: checked,
                activeColor: activeColor,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: (value) => onChanged(value ?? false),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppTypography.label),
                      if (hint != null) ...[
                        const SizedBox(height: 2),
                        Text(hint!, style: AppTypography.caption),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet seragam dengan handle dan judul.
abstract final class AppBottomSheet {
  static Future<T?> show<T>({required Widget child, String? title, bool scrollable = true}) {
    return Get.bottomSheet<T>(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(Get.context!).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.gaugeEmpty,
                    borderRadius: AppRadius.fullAll,
                  ),
                ),
              ),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                  child: Text(title, style: AppTypography.title),
                ),
              Flexible(
                child: scrollable
                    ? SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.lg), child: child)
                    : Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
    );
  }
}
