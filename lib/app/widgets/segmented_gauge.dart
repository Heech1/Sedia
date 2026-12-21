import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Gauge bergaris vertikal tipis dengan gradien (DESIGN.md §6.5).
///
/// [value] 0..1. Bagian terisi diwarnai [colors] dari kiri ke kanan.
class SegmentedGauge extends StatelessWidget {
  const SegmentedGauge({
    required this.value,
    this.colors = AppColors.gaugeCool,
    this.height = 28,
    this.showPercent = true,
    this.labels,
    super.key,
  });

  final double value;
  final List<Color> colors;
  final double height;
  final bool showPercent;

  /// Label kecil di bawah: kiri, tengah, kanan.
  final (String, String, String)? labels;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: clamped),
      duration: AppDurations.chart,
      curve: Curves.easeOutCubic,
      builder: (_, animated, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: height,
                  child: CustomPaint(painter: _GaugePainter(animated, colors)),
                ),
              ),
              if (showPercent) ...[
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 46,
                  child: Text(
                    '${(animated * 100).round()}%',
                    textAlign: TextAlign.right,
                    style: AppTypography.title,
                  ),
                ),
              ],
            ],
          ),
          if (labels != null) ...[
            const SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.only(right: showPercent ? 58 : 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(labels!.$1, style: AppTypography.micro),
                  Text(labels!.$2, style: AppTypography.micro),
                  Text(labels!.$3, style: AppTypography.micro),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.colors);

  final double value;
  final List<Color> colors;

  static const double _barWidth = 4;
  static const double _gap = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final count = ((size.width + _gap) / (_barWidth + _gap)).floor();
    if (count <= 0) return;
    final filled = (count * value).round();
    final emptyPaint = Paint()..color = AppColors.gaugeEmpty;
    for (var i = 0; i < count; i++) {
      final x = i * (_barWidth + _gap);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 0, _barWidth, size.height),
        const Radius.circular(2),
      );
      if (i < filled) {
        final t = filled <= 1 ? 1.0 : i / (filled - 1);
        canvas.drawRRect(rect, Paint()..color = Color.lerp(colors.first, colors.last, t)!);
      } else {
        canvas.drawRRect(rect, emptyPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.value != value || old.colors != colors;
}
