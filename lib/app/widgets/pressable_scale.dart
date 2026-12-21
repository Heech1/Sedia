import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';

/// Membungkus widget agar sedikit mengecil (0.98) saat ditekan.
class PressableScale extends StatefulWidget {
  const PressableScale({required this.child, this.onTap, this.enabled = true, super.key});

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (!widget.enabled || widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(scale: _pressed ? 0.98 : 1, duration: AppDurations.fast, child: widget.child),
    );
  }
}
