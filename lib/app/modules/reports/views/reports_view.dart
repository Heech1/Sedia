import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../widgets/app_bar_chart.dart';
import '../../../widgets/app_chip.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/section_card.dart';
import '../../../widgets/skeleton.dart';
import '../../../widgets/stat_card.dart';
import '../../../widgets/state_views.dart';
import '../../dashboard/widgets/dashboard_sections.dart';
import '../../shared/flow_chart.dart';
import '../../shared/sub_page_scaffold.dart';
import '../controllers/reports_controller.dart';

class ReportsView extends GetView<ReportsController> {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPageScaffold(
      title: 'Laporan',
      body: Column(
        children: [
          Obx(
            () => ChipRow(
              children: [
                for (final d in AppConstants.reportPeriods)
                  AppChip(
                    label: '$d hari terakhir',
                    selected: controller.days.value == d,
                    onTap: () => controller.setDays(d),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: controller.obx(
              (data) => _Body(controller: controller, data: data!),
              onLoading: const DashboardSkeleton(),
              onError: (message) => ErrorState(message: message ?? '', onRetry: controller.load),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.controller, required this.data});

  final ReportsController controller;
  final ReportData data;

  @override
  Widget build(BuildContext context) {
    final money = data.money;
    final period = '${controller.days.value} hari terakhir';
    final sections = <Widget>[
      Row(
        children: [
          Expanded(
            child: StatCard(
              label: 'Omzet',
              value: money.revenue,
              format: Formatters.compactCurrency,
              highlighted: true,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: StatCard(label: 'Untung bersih', value: money.profit, format: Formatters.compactCurrency),
          ),
        ],
      ),
      SectionCard(
        title: 'Rincian keuangan',
        subtitle: 'Dari barang terjual, rusak, dan dipakai · $period',
        child: Column(
          children: [
            _MoneyRow(label: 'Penjualan', value: money.revenue),
            _MoneyRow(label: 'Modal barang terjual', value: -money.cost),
            _MoneyRow(label: 'Rusak, kedaluwarsa & selisih', value: -money.loss),
            _MoneyRow(label: 'Dipakai sendiri', value: -money.ownUse),
            const Divider(height: AppSpacing.lg),
            _MoneyRow(label: 'Untung bersih', value: money.profit, emphasized: true),
            const SizedBox(height: AppSpacing.sm),
            _CashNote(purchase: money.purchase),
          ],
        ),
      ),
      SectionCard(
        title: 'Persediaan saat ini',
        subtitle: 'Nilai barang yang ada di toko sekarang',
        child: Column(
          children: [
            _MoneyRow(
              label: 'Nilai persediaan (harga beli)',
              value: data.summary.inventoryValue,
              signed: false,
            ),
            _MoneyRow(
              label: 'Potensi untung bila semua terjual',
              value: data.summary.potentialProfit,
              signed: false,
            ),
            const Divider(height: AppSpacing.lg),
            Row(
              children: [
                _MiniStat(label: 'Jenis barang', value: Formatters.number(data.summary.totalProducts)),
                _MiniStat(
                  label: 'Menipis',
                  value: Formatters.number(data.summary.lowCount),
                  color: AppColors.warning,
                ),
                _MiniStat(
                  label: 'Habis',
                  value: Formatters.number(data.summary.emptyCount),
                  color: AppColors.danger,
                ),
              ],
            ),
          ],
        ),
      ),
      SectionCard(
        title: 'Arus stok',
        subtitle: 'Masuk ${Formatters.quantity(data.totalIn)} · Keluar ${Formatters.quantity(data.totalOut)}',
        child: AppBarChart(
          groups: flowChartGroups(data.flow),
          primaryLabel: 'Masuk',
          secondaryLabel: 'Keluar',
          valueFormat: Formatters.quantity,
        ),
      ),
      if (data.topSold.isNotEmpty)
        TopSoldSection(items: data.topSold, onTapItem: controller.openProduct, period: period),
      SectionCard(
        title: 'Ekspor data',
        subtitle: 'File CSV bisa dibuka di Excel atau Google Sheets',
        child: Obx(
          () => Column(
            children: [
              _ExportTile(
                icon: LucideIcons.boxes,
                title: 'Stok semua barang',
                subtitle: 'Jumlah, nilai persediaan, dan potensi untung',
                loading: controller.exporting.value == ExportKind.stock,
                onTap: () => controller.export(ExportKind.stock),
              ),
              const Divider(),
              _ExportTile(
                icon: LucideIcons.fileSpreadsheet,
                title: 'Riwayat mutasi',
                subtitle: 'Masuk & keluar beserta omzet dan untung ${controller.days.value} hari terakhir',
                loading: controller.exporting.value == ExportKind.movements,
                onTap: () => controller.export(ExportKind.movements),
              ),
            ],
          ),
        ),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          FadeInSlide(index: i, child: sections[i]),
        ],
      ],
    );
  }
}

/// Satu baris rincian uang: label di kiri, nominal di kanan.
class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.value, this.emphasized = false, this.signed = true});

  final String label;
  final double value;
  final bool emphasized;

  /// Tampilkan tanda − untuk pengurang dan warnai untung/rugi.
  final bool signed;

  @override
  Widget build(BuildContext context) {
    // -0.0 (mis. kerugian 0 yang dinegatifkan) jangan sampai tampil "-Rp 0".
    final value = this.value == 0 ? 0.0 : this.value;
    final negative = signed && value < 0;
    final amount = negative ? '− ${Formatters.currency(-value)}' : Formatters.currency(value);
    final Color color;
    if (emphasized) {
      color = value < 0 ? AppColors.danger : AppColors.success;
    } else {
      color = negative ? AppColors.textSecondary : AppColors.textPrimary;
    }
    final style = emphasized ? AppTypography.title : AppTypography.bodyStrong;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasized
                  ? AppTypography.bodyStrong
                  : AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(amount, style: style.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Belanja kulakan: uang keluar, tetapi bukan pengurang untung.
class _CashNote extends StatelessWidget {
  const _CashNote({required this.purchase});

  final double purchase;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(color: AppColors.surfaceMuted, borderRadius: AppRadius.mdAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.shoppingCart, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Belanja kulakan '),
                  TextSpan(
                    text: Formatters.currency(purchase),
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const TextSpan(text: '. Uang ini jadi persediaan, jadi tidak mengurangi untung.'),
                ],
              ),
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, this.color = AppColors.textPrimary});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTypography.headline.copyWith(color: color)),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _ExportTile extends StatelessWidget {
  const _ExportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.loading,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(color: AppColors.successSoft, borderRadius: AppRadius.mdAll),
              child: Icon(icon, size: 20, color: AppColors.success),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong),
                  Text(subtitle, style: AppTypography.caption),
                ],
              ),
            ),
            if (loading)
              const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            else
              const Icon(LucideIcons.share2, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
