import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/enums.dart';
import '../../../widgets/app_bar_chart.dart';
import '../../../widgets/circle_icon_button.dart';
import '../../../widgets/offline_banner.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/section_card.dart';
import '../../../widgets/sedia_logo.dart';
import '../../../widgets/skeleton.dart';
import '../../../widgets/stat_card.dart';
import '../../../widgets/state_views.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_sections.dart';
import '../../shared/flow_chart.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.refreshAll,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _TopBar(controller: controller)),
            SliverToBoxAdapter(
              child: Obx(
                () => PageHeader(
                  subtitle: controller.greeting,
                  title: controller.profile.value?.storeName ?? 'Tokoku',
                  trailing: CircleIconButton(
                    icon: LucideIcons.chartColumn,
                    tooltip: 'Laporan',
                    onPressed: controller.openReports,
                    size: 44,
                    iconSize: 20,
                    background: AppColors.surface,
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: OfflineBanner()),
            SliverToBoxAdapter(
              child: controller.obx(
                (data) => data!.isEmpty
                    ? _EmptyDashboard(controller: controller)
                    : _Content(controller: controller, data: data),
                onLoading: const DashboardSkeleton(),
                onError: (message) => ErrorState(message: message ?? '', onRetry: controller.load),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.bottomNavClearance)),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, 0),
      child: Row(
        children: [
          const SediaLogo(),
          const Spacer(),
          CircleIconButton.plain(
            icon: LucideIcons.search,
            tooltip: 'Cari barang',
            onPressed: controller.openProducts,
          ),
          Obx(
            () => CircleIconButton.plain(
              icon: LucideIcons.bell,
              tooltip: 'Daftar kulakan',
              showBadge: controller.restockCount.value > 0,
              onPressed: controller.openRestock,
            ),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.controller, required this.data});

  final DashboardController controller;
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final trend = data.outTrend;
    final sections = <Widget>[
      Row(
        children: [
          Expanded(
            child: StatCard(
              label: 'Nilai persediaan',
              value: data.summary.inventoryValue,
              format: Formatters.compactCurrency,
              highlighted: true,
              onTap: controller.openReports,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: StatCard(
              label: 'Keluar hari ini',
              value: data.outToday,
              format: Formatters.quantity,
              trend: trend == null ? null : TrendChip(percent: trend),
              onTap: controller.openHistory,
            ),
          ),
        ],
      ),
      QuickActions(controller: controller),
      SectionCard(
        title: 'Arus stok',
        subtitle: 'Barang masuk dan keluar 7 hari terakhir',
        trailing: PeriodPill(label: '7 hari', onTap: controller.openReports),
        child: AppBarChart(
          groups: flowChartGroups(data.flow),
          primaryLabel: 'Masuk',
          secondaryLabel: 'Keluar',
          valueFormat: Formatters.quantity,
        ),
      ),
      RestockSection(controller: controller, data: data),
      if (data.topSold.isNotEmpty) TopSoldSection(items: data.topSold, onTapItem: controller.openProduct),
      if (data.health.isNotEmpty) CategoryHealthSection(items: data.health),
      RecentActivitySection(controller: controller, data: data),
    ];

    return Padding(
      padding: AppSpacing.screen,
      child: Column(
        children: [
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            FadeInSlide(index: i, child: sections[i]),
          ],
        ],
      ),
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screen,
      child: Column(
        children: [
          EmptyState(
            icon: LucideIcons.packagePlus,
            title: 'Mulai catat barang pertamamu',
            message: 'Tambahkan barang dagangan beserta stok awal. Ringkasan dan grafik akan muncul di sini.',
            actionLabel: 'Tambah barang',
            actionIcon: LucideIcons.plus,
            onAction: controller.addProduct,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Punya barang berbarcode? Ketuk Scan di bawah untuk langsung menambahkan.',
            style: AppTypography.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Dipakai juga oleh tombol aksi cepat.
extension on MovementType {
  String get quickLabel => this == MovementType.stockIn ? 'Masuk' : 'Keluar';
}

/// Baris aksi cepat: Scan, Masuk, Keluar, Tambah.
class QuickActions extends StatelessWidget {
  const QuickActions({required this.controller, super.key});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        QuickActionButton(
          icon: LucideIcons.scanLine,
          label: 'Scan',
          onTap: controller.openScanner,
          primary: true,
        ),
        QuickActionButton(
          icon: LucideIcons.arrowDownLeft,
          label: MovementType.stockIn.quickLabel,
          onTap: () => controller.recordMovement(MovementType.stockIn),
        ),
        QuickActionButton(
          icon: LucideIcons.arrowUpRight,
          label: MovementType.stockOut.quickLabel,
          onTap: () => controller.recordMovement(MovementType.stockOut),
        ),
        QuickActionButton(icon: LucideIcons.packagePlus, label: 'Barang baru', onTap: controller.addProduct),
      ],
    );
  }
}
