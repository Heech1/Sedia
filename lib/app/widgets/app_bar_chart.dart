import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Satu kelompok batang (mis. satu hari): seri utama & seri pembanding.
class BarGroup {
  const BarGroup({required this.label, required this.primary, required this.secondary});

  final String label;
  final double primary;
  final double secondary;
}

/// Grafik batang berkelompok bergaya referensi (DESIGN.md §6.4):
/// batang biru solid + batang abu berpola arsir, tooltip gelap saat diketuk,
/// animasi tumbuh dari bawah. Digambar sendiri dengan [CustomPainter].
class AppBarChart extends StatefulWidget {
  const AppBarChart({
    required this.groups,
    required this.primaryLabel,
    required this.secondaryLabel,
    this.height = 210,
    this.valueFormat = _defaultFormat,
    super.key,
  });

  final List<BarGroup> groups;
  final String primaryLabel;
  final String secondaryLabel;
  final double height;
  final String Function(double value) valueFormat;

  static String _defaultFormat(double v) => v.round().toString();

  @override
  State<AppBarChart> createState() => _AppBarChartState();
}

class _AppBarChartState extends State<AppBarChart> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: AppDurations.chart)
    ..forward();
  late final Animation<double> _progress = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);

  int? _selected;

  @override
  void didUpdateWidget(covariant AppBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.groups.length != widget.groups.length) {
      _selected = null;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap(Offset position, Size size) {
    final layout = _ChartLayout(size, widget.groups.length);
    final index = layout.groupAt(position.dx);
    setState(() => _selected = index == _selected ? null : index);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, widget.height);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _onTap(d.localPosition, size),
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (_, _) => CustomPaint(
                    size: size,
                    painter: _BarChartPainter(
                      groups: widget.groups,
                      progress: _progress.value,
                      selected: _selected,
                      format: widget.valueFormat,
                      primaryLabel: widget.primaryLabel,
                      secondaryLabel: widget.secondaryLabel,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Legend(color: AppColors.primary, label: widget.primaryLabel),
            const SizedBox(width: AppSpacing.lg),
            _Legend(color: AppColors.hatchLine, label: widget.secondaryLabel),
          ],
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}

/// Perhitungan posisi bersama untuk painter dan deteksi ketukan.
class _ChartLayout {
  _ChartLayout(this.size, this.count);

  final Size size;
  final int count;

  static const double axisWidth = 34;
  static const double labelHeight = 22;
  static const double topPadding = 8;

  double get chartLeft => axisWidth;
  double get chartWidth => size.width - axisWidth;
  double get chartBottom => size.height - labelHeight;
  double get chartHeight => chartBottom - topPadding;
  double get slot => count == 0 ? 0 : chartWidth / count;

  double barWidth() => math.min(14, slot * 0.28);

  double groupCenter(int i) => chartLeft + slot * i + slot / 2;

  int? groupAt(double dx) {
    if (count == 0 || dx < chartLeft) return null;
    final i = ((dx - chartLeft) / slot).floor();
    return (i >= 0 && i < count) ? i : null;
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.groups,
    required this.progress,
    required this.selected,
    required this.format,
    required this.primaryLabel,
    required this.secondaryLabel,
  });

  final List<BarGroup> groups;
  final double progress;
  final int? selected;
  final String Function(double) format;
  final String primaryLabel;
  final String secondaryLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = _ChartLayout(size, groups.length);
    final maxValue = _niceMax(
      groups.fold<double>(0, (m, g) => math.max(m, math.max(g.primary, g.secondary))),
    );

    _paintAxis(canvas, layout, maxValue);
    if (groups.isEmpty) return;

    final barWidth = layout.barWidth();
    const gap = 4.0;
    for (var i = 0; i < groups.length; i++) {
      final g = groups[i];
      final center = layout.groupCenter(i);
      final dim = selected != null && selected != i;

      final primaryHeight = layout.chartHeight * (g.primary / maxValue) * progress;
      final secondaryHeight = layout.chartHeight * (g.secondary / maxValue) * progress;

      final primaryRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          center - barWidth - gap / 2,
          layout.chartBottom - primaryHeight,
          barWidth,
          primaryHeight,
        ),
        const Radius.circular(4),
      );
      final secondaryRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(center + gap / 2, layout.chartBottom - secondaryHeight, barWidth, secondaryHeight),
        const Radius.circular(4),
      );

      canvas.drawRRect(primaryRect, Paint()..color = AppColors.primary.withValues(alpha: dim ? 0.35 : 1));
      _paintHatched(canvas, secondaryRect, dim: dim);

      _paintText(
        canvas,
        g.label,
        Offset(center, layout.chartBottom + 6),
        AppTypography.micro.copyWith(color: selected == i ? AppColors.textPrimary : AppColors.textTertiary),
        align: TextAlign.center,
      );
    }

    final sel = selected;
    if (sel != null && sel < groups.length) _paintTooltip(canvas, layout, sel, maxValue);
  }

  void _paintAxis(Canvas canvas, _ChartLayout layout, double maxValue) {
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    const steps = 4;
    for (var s = 0; s <= steps; s++) {
      final value = maxValue / steps * s;
      final y = layout.chartBottom - layout.chartHeight * (s / steps);
      if (s > 0) {
        _dashedLine(canvas, Offset(layout.chartLeft, y), Offset(layout.size.width, y), gridPaint);
      }
      _paintText(canvas, _compact(value), Offset(0, y - 7), AppTypography.micro);
    }
  }

  void _paintHatched(Canvas canvas, RRect rect, {required bool dim}) {
    if (rect.height <= 0) return;
    canvas
      ..save()
      ..clipRRect(rect)
      ..drawRRect(rect, Paint()..color = AppColors.hatchFill);
    final line = Paint()
      ..color = AppColors.hatchLine.withValues(alpha: dim ? 0.4 : 1)
      ..strokeWidth = 1.4;
    final r = rect.outerRect;
    for (var x = r.left - r.height; x < r.right; x += 5) {
      canvas.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), line);
    }
    canvas.restore();
  }

  void _paintTooltip(Canvas canvas, _ChartLayout layout, int i, double maxValue) {
    final g = groups[i];
    final title = TextPainter(
      text: TextSpan(
        text: '+${format(g.primary)}  −${format(g.secondary)}',
        style: AppTypography.label.copyWith(color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final sub = TextPainter(
      text: TextSpan(
        text: '$primaryLabel · $secondaryLabel',
        style: AppTypography.micro.copyWith(color: Colors.white70),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final width = math.max(title.width, sub.width) + 20;
    const height = 44.0;
    final top =
        layout.chartBottom - layout.chartHeight * (math.max(g.primary, g.secondary) / maxValue) - height - 8;
    final left = (layout.groupCenter(i) - width / 2).clamp(0.0, layout.size.width - width);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, math.max(0, top), width, height),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, Paint()..color = AppColors.ink);
    title.paint(canvas, Offset(rect.left + 10, rect.top + 7));
    sub.paint(canvas, Offset(rect.left + 10, rect.top + 25));
  }

  void _dashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 4.0;
    const space = 4.0;
    var x = a.dx;
    while (x < b.dx) {
      canvas.drawLine(Offset(x, a.dy), Offset(math.min(x + dash, b.dx), a.dy), paint);
      x += dash + space;
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset at,
    TextStyle style, {
    TextAlign align = TextAlign.left,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout();
    final dx = align == TextAlign.center ? at.dx - painter.width / 2 : at.dx;
    painter.paint(canvas, Offset(dx, at.dy));
  }

  /// Bulatkan nilai maksimum ke angka "cantik" (5, 10, 20, 50, 100, ...).
  static double _niceMax(double value) {
    if (value <= 0) return 4;
    final exponent = math.pow(10, (math.log(value) / math.ln10).floor()).toDouble();
    for (final m in [1, 2, 2.5, 5, 10]) {
      if (value <= m * exponent) return m * exponent;
    }
    return 10 * exponent;
  }

  static String _compact(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(v % 1000 == 0 ? 0 : 1)}rb';
    return v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter old) =>
      old.progress != progress || old.selected != selected || old.groups != groups;
}
