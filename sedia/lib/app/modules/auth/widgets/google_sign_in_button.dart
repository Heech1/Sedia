import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_button.dart';

/// Pemisah "atau" + tombol "Lanjutkan dengan Google".
class GoogleSignInSection extends StatelessWidget {
  const GoogleSignInSection({required this.onPressed, required this.isLoading, super.key});

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        const Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text('atau', style: AppTypography.caption),
            ),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Lanjutkan dengan Google',
          variant: AppButtonVariant.secondary,
          leading: const GoogleLogo(),
          isLoading: isLoading,
          onPressed: onPressed,
        ),
      ],
    );
  }
}

/// Logo "G" Google empat warna, digambar langsung (tanpa file gambar).
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({this.size = 20, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    double rad(double degrees) => degrees * math.pi / 180;
    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    // Sudut searah jarum jam dari arah kanan (0° = kanan, 90° = bawah).
    canvas
      ..drawArc(rect, rad(0), rad(45), false, arc(_blue))
      ..drawArc(rect, rad(45), rad(90), false, arc(_green))
      ..drawArc(rect, rad(135), rad(75), false, arc(_yellow))
      ..drawArc(rect, rad(210), rad(105), false, arc(_red));

    // Batang horizontal biru dari tengah ke kanan.
    final center = size.center(Offset.zero);
    canvas.drawRect(
      Rect.fromLTRB(center.dx, center.dy - stroke / 2, size.width, center.dy + stroke / 2),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(_GoogleLogoPainter oldDelegate) => false;
}
