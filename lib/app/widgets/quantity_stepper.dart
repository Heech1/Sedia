import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/utils/formatters.dart';
import '../core/utils/input_formatters.dart';

/// Input jumlah dengan tombol − dan + (DESIGN.md §6.14).
///
/// Angka tetap bisa diketik langsung (mendukung desimal untuk kg/liter).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.controller,
    required this.onChanged,
    this.unit,
    this.compact = false,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<double> onChanged;
  final String? unit;
  final bool compact;

  double get _value => (Formatters.parseNumber(controller.text) ?? 0).toDouble();

  void _step(double delta) {
    final next = (_value + delta).clamp(0, double.infinity).toDouble();
    controller.text = Formatters.quantity(next).replaceAll('.', '');
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 34.0 : 48.0;
    final style = compact ? AppTypography.bodyStrong : AppTypography.display;
    // Versi ringkas biasanya diletakkan di atas latar abu-abu, jadi tombolnya putih.
    final background = compact ? AppColors.surface : AppColors.surfaceMuted;
    return Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        _RoundButton(
          icon: LucideIcons.minus,
          size: buttonSize,
          tooltip: 'Kurangi',
          onTap: () => _step(-1),
          background: background,
        ),
        SizedBox(width: compact ? AppSpacing.xxs : AppSpacing.sm),
        if (compact) SizedBox(width: 52, child: _field(style)) else Expanded(child: _field(style)),
        SizedBox(width: compact ? AppSpacing.xxs : AppSpacing.sm),
        _RoundButton(
          icon: LucideIcons.plus,
          size: buttonSize,
          tooltip: 'Tambah',
          onTap: () => _step(1),
          background: background,
        ),
      ],
    );
  }

  Widget _field(TextStyle style) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          textAlign: TextAlign.center,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [DecimalInputFormatter()],
          style: style,
          onChanged: (_) => onChanged(_value),
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            hintText: '0',
            contentPadding: EdgeInsets.zero,
          ),
        ),
        if (!compact && unit != null) Text(unit!, style: AppTypography.caption),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.size,
    required this.tooltip,
    required this.onTap,
    required this.background,
  });

  final IconData icon;
  final double size;
  final String tooltip;
  final VoidCallback onTap;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Icon(icon, size: size * 0.42, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
