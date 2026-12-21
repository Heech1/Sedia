import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import 'app_card.dart';

/// Efek kilau (shimmer) untuk kerangka loading — tanpa paket tambahan.
class Shimmer extends StatefulWidget {
  const Shimmer({required this.child, super.key});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value * 2 - 0.5;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: const [AppColors.skeletonBase, AppColors.skeletonHighlight, AppColors.skeletonBase],
            stops: [t - 0.3, t, t + 0.3].map((s) => s.clamp(0.0, 1.0)).toList(),
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// Kotak abu-abu pengganti konten saat loading.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({this.width, this.height = 14, this.radius = 8, super.key});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: AppColors.skeletonBase, borderRadius: BorderRadius.circular(radius)),
    );
  }
}

/// Kerangka baris list (thumbnail + dua baris teks).
class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          SkeletonBox(width: 40, height: 40, radius: 10),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [SkeletonBox(width: 140), SizedBox(height: 6), SkeletonBox(width: 90, height: 10)],
            ),
          ),
          SkeletonBox(width: 48, height: 18),
        ],
      ),
    );
  }
}

/// Kerangka daftar dalam kartu.
class SkeletonList extends StatelessWidget {
  const SkeletonList({this.count = 6, this.padding = AppSpacing.screen, super.key});

  final int count;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Padding(
        padding: padding,
        child: AppCard(child: Column(children: List.generate(count, (_) => const SkeletonListTile()))),
      ),
    );
  }
}

/// Kerangka Beranda: dua kartu angka + kartu grafik + kartu daftar.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Padding(
        padding: AppSpacing.screen,
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(child: AppCard(child: SizedBox(height: 64))),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: AppCard(child: SizedBox(height: 64))),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const AppCard(child: SizedBox(height: 240, width: double.infinity)),
            const SizedBox(height: AppSpacing.sm),
            AppCard(child: Column(children: List.generate(3, (_) => const SkeletonListTile()))),
          ],
        ),
      ),
    );
  }
}
