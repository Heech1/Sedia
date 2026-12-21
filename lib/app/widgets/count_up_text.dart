import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// Angka yang "menghitung naik" saat pertama tampil atau saat nilainya berubah.
class CountUpText extends StatelessWidget {
  const CountUpText({required this.value, required this.format, this.style, super.key});

  final double value;
  final String Function(double value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: AppDurations.countUp,
      curve: Curves.easeOutCubic,
      builder: (_, animated, _) =>
          Text(format(animated), style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
