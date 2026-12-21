import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/product.dart';
import '../../../data/models/report_models.dart';
import '../../../data/models/stock_movement.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/movement_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/report_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../services/stock_alert_service.dart';
import '../../../services/sync_service.dart';
import '../../home/controllers/home_controller.dart';
import '../../shared/auto_reload_mixin.dart';
import '../../shared/category_lookup_mixin.dart';

/// Semua data yang ditampilkan Beranda.
class DashboardData {
  const DashboardData({
    required this.summary,
    required this.flow,
    required this.restock,
    required this.topSold,
    required this.health,
    required this.recent,
  });

  final StockSummary summary;
  final List<DailyFlow> flow;
  final List<Product> restock;
  final List<TopProduct> topSold;
  final List<CategoryHealth> health;
  final List<StockMovement> recent;

  double get outToday => flow.isEmpty ? 0 : flow.last.outQty;
  double get outYesterday => flow.length < 2 ? 0 : flow[flow.length - 2].outQty;

  /// Perubahan barang keluar hari ini vs kemarin (null bila kemarin 0).
  double? get outTrend => outYesterday == 0 ? null : (outToday - outYesterday) / outYesterday * 100;

  bool get isEmpty => summary.totalProducts == 0;
}

class DashboardController extends GetxController
    with StateMixin<DashboardData>, CategoryLookupMixin, AutoReloadMixin {
  DashboardController(
    this._reports,
    this._products,
    this._movements,
    this._auth,
    this._stockAlert,
    this._sync,
  );

  final ReportRepository _reports;
  final ProductRepository _products;
  final MovementRepository _movements;
  final AuthService _auth;
  final StockAlertService _stockAlert;
  final SyncService _sync;

  static const int chartDays = 7;

  Rxn<UserProfile> get profile => _auth.profile;
  RxInt get restockCount => _stockAlert.restockCount;

  String get greeting => '${Formatters.greeting()}, ${profile.value?.firstName ?? ''}'.trim();

  @override
  void onInit() {
    super.onInit();
    change(null, status: RxStatus.loading());
    reloadOn([_reports.changes], load);
    watchCategories();
    load();
  }

  /// Tarik untuk segarkan: sinkron ke cloud dulu, lalu muat ulang.
  Future<void> refreshAll() async {
    await _sync.syncNow();
    await load();
  }

  Future<void> load() async {
    try {
      await loadCategories();
      final results = await Future.wait<Object>([
        _reports.summary(),
        _reports.dailyFlow(chartDays),
        _products.getNeedingRestock(limit: 5),
        _reports.topSold(chartDays),
        _reports.categoryHealth(),
        _movements.getHistory(limit: 5),
      ]);
      change(
        DashboardData(
          summary: results[0] as StockSummary,
          flow: results[1] as List<DailyFlow>,
          restock: results[2] as List<Product>,
          topSold: results[3] as List<TopProduct>,
          health: results[4] as List<CategoryHealth>,
          recent: results[5] as List<StockMovement>,
        ),
        status: RxStatus.success(),
      );
    } catch (error) {
      change(state, status: RxStatus.error(AppException.from(error).message));
    }
  }

  // ---------- Navigasi ----------

  void openScanner() => Get.find<HomeController>().openScanner();
  void openProducts() => Get.find<HomeController>().goToTab(1);
  void openHistory() => Get.find<HomeController>().goToTab(3);
  void openRestock() => Get.toNamed<void>(Routes.restock);
  void openReports() => Get.toNamed<void>(Routes.reports);
  void openProduct(String id) => Get.toNamed<void>(Routes.productDetail, arguments: id);
  void addProduct() => Get.toNamed<void>(Routes.productForm);
  void recordMovement(MovementType type) => Get.toNamed<void>(Routes.movementForm, arguments: {'type': type});
}
