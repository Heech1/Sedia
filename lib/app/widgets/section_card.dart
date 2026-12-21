import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'app_card.dart';
import 'circle_icon_button.dart';

/// Kartu berjudul dengan tombol panah "lihat semua" (DESIGN.md §6.2).
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.onMore,
    this.moreTooltip = 'Lihat semua',
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback? onMore;
  final String moreTooltip;

  /// Widget di kanan judul (mis. pil periode). Menggantikan tombol panah.
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.title),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: AppTypography.caption),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onMore != null)
                CircleIconButton(icon: LucideIcons.arrowRight, onPressed: onMore, tooltip: moreTooltip),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

/// Baris judul kolom tabel di dalam kartu (teks kecil abu-abu).
class TableHeaderRow extends StatelessWidget {
  const TableHeaderRow({required this.labels, this.flexes, super.key});

  final List<String> labels;
  final List<int>? flexes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              flex: flexes?[i] ?? (i == 0 ? 3 : 1),
              child: Text(
                labels[i],
                textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
              ),
            ),
        ],
      ),
    );
  }
}
