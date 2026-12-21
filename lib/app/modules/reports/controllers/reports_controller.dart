import 'dart:async';

import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/report_models.dart';
import '../../../data/repositories/report_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/money_calculator.dart';
import '../../../services/report_exporter.dart';
import '../../../services/share_service.dart';
import '../../../widgets/app_feedback.dart';
import '../../shared/auto_reload_mixin.dart';

/// Data satu periode laporan.
class ReportData {
  const ReportData({required this.summary, required this.money, required this.flow, required this.topSold});

  final StockSummary summary;

  /// Omzet, modal, kerugian, dan untung pada periode terpilih.
  final MovementMoney money;
  final List<DailyFlow> flow;
  final List<TopProduct> topSold;

  double get totalIn => flow.fold(0, (sum, d) => sum + d.inQty);
  double get totalOut => flow.fold(0, (sum, d) => sum + d.outQty);
}

/// Jenis file CSV yang bisa diekspor.
enum ExportKind { stock, movements }

class ReportsController extends GetxController with StateMixin<ReportData>, AutoReloadMixin {
  ReportsController(this._reports, this._exporter, this._share);

  final ReportRepository _reports;
  final ReportExporter _exporter;
  final ShareService _share;

  final RxInt days = AppConstants.reportPeriods.first.obs;
  final Rxn<ExportKind> exporting = Rxn<ExportKind>();

  @override
  void onInit() {
    super.onInit();
    change(null, status: RxStatus.loading());
    // Ikut diperbarui saat barang/mutasi berubah (mis. harga diubah lalu
    // kembali ke halaman ini), sama seperti Beranda.
    reloadOn([_reports.changes], load);
    load();
  }

  Future<void> load() async {
    try {
      final results = await Future.wait<Object>([
        _reports.summary(),
        _reports.dailyFlow(days.value),
        _reports.topSold(days.value),
        _reports.money(days.value),
      ]);
      change(
        ReportData(
          summary: results[0] as StockSummary,
          flow: results[1] as List<DailyFlow>,
          topSold: results[2] as List<TopProduct>,
          money: results[3] as MovementMoney,
        ),
        status: RxStatus.success(),
      );
    } catch (error) {
      change(null, status: RxStatus.error(AppException.from(error).message));
    }
  }

  void setDays(int value) {
    if (days.value == value) return;
    days.value = value;
    load();
  }

  void openProduct(String id) => Get.toNamed<void>(Routes.productDetail, arguments: id);

  // ---------- Ekspor CSV ----------

  Future<void> export(ExportKind kind) async {
    if (exporting.value != null) return;
    exporting.value = kind;
    try {
      switch (kind) {
        case ExportKind.stock:
          await _share.shareCsv(
            fileName: ReportExporter.fileName('sedia-stok'),
            rows: await _exporter.stockRows(),
            message: 'Laporan stok barang - Sedia',
          );
        case ExportKind.movements:
          await _share.shareCsv(
            fileName: ReportExporter.fileName('sedia-mutasi-${days.value}hari'),
            rows: await _exporter.movementRows(days.value),
            message: 'Riwayat mutasi stok ${days.value} hari - Sedia',
          );
      }
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      exporting.value = null;
    }
  }
}
