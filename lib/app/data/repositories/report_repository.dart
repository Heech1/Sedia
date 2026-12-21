import '../datasources/local/app_database.dart';
import '../datasources/local/category_local_source.dart';
import '../datasources/local/movement_local_source.dart';
import '../datasources/local/product_local_source.dart';
import '../models/enums.dart';
import '../../services/money_calculator.dart';
import '../models/report_models.dart';

/// Perhitungan ringkasan untuk Beranda dan Laporan (semuanya dari data lokal,
/// jadi tetap bisa dibuka tanpa internet).
class ReportRepository {
  ReportRepository(this._database, this._products, this._movements, this._categories);

  final AppDatabase _database;
  final ProductLocalSource _products;
  final MovementLocalSource _movements;
  final CategoryLocalSource _categories;

  /// Berubah setiap kali barang, mutasi, atau kategori berubah.
  Stream<String> get changes => _database.changesOf({Tables.products, Tables.movements, Tables.categories});

  Future<StockSummary> summary() async {
    final products = await _products.getActive();
    var low = 0;
    var empty = 0;
    var value = 0.0;
    var profit = 0.0;
    for (final p in products) {
      if (p.status == StockStatus.low) low++;
      if (p.status == StockStatus.empty) empty++;
      value += p.stockValue;
      profit += p.stock * p.margin;
    }
    return StockSummary(
      totalProducts: products.length,
      lowCount: low,
      emptyCount: empty,
      inventoryValue: value,
      potentialProfit: profit,
    );
  }

  /// Arus masuk/keluar harian untuk [days] hari terakhir (termasuk hari ini).
  Future<List<DailyFlow>> dailyFlow(int days) => _movements.dailyFlow(from: _startOfDay(days), days: days);

  Future<List<TopProduct>> topSold(int days, {int limit = 5}) =>
      _movements.topSold(from: _startOfDay(days), limit: limit);

  /// Mutasi [days] hari terakhir beserta nilai uangnya (terbaru di atas).
  /// Mutasi lama tanpa harga tersimpan memakai harga barang saat ini.
  Future<List<PricedMovement>> pricedMovements(int days) async {
    final movements = await _movements.query(from: _startOfDay(days));
    final prices = await _products.priceMap();
    return movements.map((m) {
      final buy = m.buyPrice ?? prices[m.productId]?.buy ?? 0;
      final sell = m.sellPrice ?? prices[m.productId]?.sell ?? 0;
      return PricedMovement(
        movement: m,
        buyPrice: buy,
        sellPrice: sell,
        money: MovementMoney.of(m, buy: buy, sell: sell),
      );
    }).toList();
  }

  /// Total omzet, modal, kerugian, dan untung [days] hari terakhir.
  Future<MovementMoney> money(int days) async =>
      (await pricedMovements(days)).fold<MovementMoney>(MovementMoney.zero, (sum, p) => sum + p.money);

  /// Persentase barang aman per kategori (kategori tanpa barang dilewati).
  Future<List<CategoryHealth>> categoryHealth() async {
    final categories = await _categories.getActive();
    final products = await _products.getActive();
    final result = <CategoryHealth>[];
    for (final category in categories) {
      final items = products.where((p) => p.categoryId == category.id);
      if (items.isEmpty) continue;
      result.add(
        CategoryHealth(
          category: category,
          totalProducts: items.length,
          safeProducts: items.where((p) => p.status == StockStatus.safe).length,
          lowProducts: items.where((p) => p.status == StockStatus.low).length,
          emptyProducts: items.where((p) => p.status == StockStatus.empty).length,
        ),
      );
    }
    // Kategori yang paling butuh perhatian tampil paling atas.
    result.sort((a, b) => a.safeRatio.compareTo(b.safeRatio));
    return result;
  }

  DateTime _startOfDay(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).subtract(Duration(days: days - 1));
  }
}
