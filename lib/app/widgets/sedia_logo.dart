import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

/// Logo Sedia: kotak kardus (barang/stok) + tulisan "Sedia".
class SediaLogo extends StatelessWidget {
  const SediaLogo({this.size = 26, this.color = AppColors.primary, this.showWordmark = true, super.key});

  final double size;
  final Color color;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppConstants.appName,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SediaMark(size: size, color: color),
          if (showWordmark) ...[
            SizedBox(width: size * 0.32),
            Text(
              AppConstants.appName,
              style: AppTypography.title.copyWith(
                fontSize: size * 0.78,
                fontWeight: FontWeight.w800,
                color: color == AppColors.primary ? AppColors.textPrimary : color,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Simbol logo saja: kotak kardus isometrik dengan selotip di tutupnya.
///
/// Geometrinya sama dengan ikon aplikasi (assets/images/app_icon.png).
class SediaMark extends StatelessWidget {
  const SediaMark({this.size = 26, this.color = AppColors.primary, super.key});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _BoxMarkPainter(color)),
    );
  }
}

class _BoxMarkPainter extends CustomPainter {
  _BoxMarkPainter(this.color);

  final Color color;

  // Titik-titik kotak dalam satuan 0..1.
  static const _top = Offset(0.5, 0.06);
  static const _right = Offset(0.94, 0.29);
  static const _center = Offset(0.5, 0.52);
  static const _left = Offset(0.06, 0.29);
  static const _bottomLeft = Offset(0.06, 0.75);
  static const _bottomRight = Offset(0.94, 0.75);
  static const _bottom = Offset(0.5, 0.98);

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(Offset o) => Offset(o.dx * size.width, o.dy * size.height);
    Path face(List<Offset> points) => Path()..addPolygon(points.map(p).toList(), true);
    Paint fill(double alpha) => Paint()..color = color.withValues(alpha: alpha);

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas
      ..drawPath(face([_left, _center, _bottom, _bottomLeft]), fill(0.82)) // sisi kiri
      ..drawPath(face([_center, _right, _bottomRight, _bottom]), fill(0.62)) // sisi kanan
      ..drawPath(face([_top, _right, _center, _left]), fill(1)); // tutup

    // Garis pemisah antar sisi dibuat transparan agar kotak terlihat tegas.
    final gap = Paint()
      ..blendMode = BlendMode.clear
      ..strokeWidth = size.width * 0.03;
    canvas
      ..drawLine(p(_left), p(_center), gap)
      ..drawLine(p(_center), p(_right), gap)
      ..drawLine(p(_center), p(_bottom), gap);

    // Selotip di tutup: "melubangi" tutup sebagian (dstOut) sehingga warna latar
    // ikut tembus. Kalau digambar biasa, selotip biru di atas tutup biru tidak
    // akan terlihat pada logo berwarna.
    final from = Offset.lerp(_top, _left, 0.5)!;
    final to = Offset.lerp(_right, _center, 0.5)!;
    const half = Offset(0.037, -0.02);
    final tape = Paint()
      ..blendMode = BlendMode.dstOut
      ..color = const Color(0x91000000); // sisa ±43% warna tutup
    canvas
      ..drawPath(face([from - half, from + half, to + half, to - half]), tape)
      ..restore();
  }

  @override
  bool shouldRepaint(_BoxMarkPainter oldDelegate) => oldDelegate.color != color;
}
