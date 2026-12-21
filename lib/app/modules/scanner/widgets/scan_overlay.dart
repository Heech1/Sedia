import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// Lapisan gelap dengan lubang bingkai pemindaian dan sudut biru.
class ScanOverlay extends StatelessWidget {
  const ScanOverlay({required this.frameSize, super.key});

  final double frameSize;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _OverlayPainter(frameSize: frameSize)),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  _OverlayPainter({required this.frameSize});

  final double frameSize;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: frameSize,
      height: frameSize * 0.72,
    );
    final hole = RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.xl));

    final overlay = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(hole)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(overlay, Paint()..color = Colors.black.withValues(alpha: 0.55));

    // Sudut bingkai.
    const corner = 28.0;
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final r = rect;
    final path = Path()
      ..moveTo(r.left, r.top + corner)
      ..lineTo(r.left, r.top + 12)
      ..quadraticBezierTo(r.left, r.top, r.left + 12, r.top)
      ..lineTo(r.left + corner, r.top)
      ..moveTo(r.right - corner, r.top)
      ..lineTo(r.right - 12, r.top)
      ..quadraticBezierTo(r.right, r.top, r.right, r.top + 12)
      ..lineTo(r.right, r.top + corner)
      ..moveTo(r.right, r.bottom - corner)
      ..lineTo(r.right, r.bottom - 12)
      ..quadraticBezierTo(r.right, r.bottom, r.right - 12, r.bottom)
      ..lineTo(r.right - corner, r.bottom)
      ..moveTo(r.left + corner, r.bottom)
      ..lineTo(r.left + 12, r.bottom)
      ..quadraticBezierTo(r.left, r.bottom, r.left, r.bottom - 12)
      ..lineTo(r.left, r.bottom - corner);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_OverlayPainter oldDelegate) => oldDelegate.frameSize != frameSize;
}
