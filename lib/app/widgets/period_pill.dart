import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';

/// Pil biru kecil berisi periode + panah bawah ("7 hari ▾").
class PeriodPill extends StatelessWidget {
  const PeriodPill({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 4),
              const Icon(LucideIcons.chevronDown, size: 14, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
