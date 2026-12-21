import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Tombol ikon bulat (panah "lihat semua", lonceng, tutup, dll).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 36,
    this.iconSize = 18,
    this.background = AppColors.surfaceMuted,
    this.foreground = AppColors.textPrimary,
    this.showBadge = false,
    super.key,
  });

  /// Varian tanpa latar (ikon polos di top bar).
  const CircleIconButton.plain({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.showBadge = false,
    super.key,
  }) : size = 44,
       iconSize = 22,
       background = Colors.transparent,
       foreground = AppColors.textPrimary;

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final double iconSize;
  final Color background;
  final Color foreground;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: iconSize, color: foreground, semanticLabel: tooltip),
                if (showBadge)
                  Positioned(
                    top: size * 0.22,
                    right: size * 0.24,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.background, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
