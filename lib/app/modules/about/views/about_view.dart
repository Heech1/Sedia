import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/sedia_logo.dart';
import '../../shared/sub_page_scaffold.dart';

/// Halaman statis: info aplikasi.
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPageScaffold(
      title: 'Tentang',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.xlAll),
                  child: const Center(child: SediaMark(size: 36, color: Colors.white)),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(AppConstants.appName, style: AppTypography.headline),
                const Text('Versi ${AppConstants.appVersion}', style: AppTypography.caption),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Aplikasi pencatat stok untuk toko sembako dan grosir kecil. '
                  'Catat barang masuk-keluar lewat scan barcode, dapat peringatan saat stok menipis, '
                  'dan tetap bisa dipakai tanpa internet.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
