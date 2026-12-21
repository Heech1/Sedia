import '../../services/money_calculator.dart';
import 'product_category.dart';
import 'stock_movement.dart';

/// Total barang masuk dan keluar pada satu hari (untuk grafik).
class DailyFlow {
  const DailyFlow({required this.date, required this.inQty, required this.outQty});

  final DateTime date;
  final double inQty;
  final double outQty;
}

/// Barang dengan jumlah keluar terbanyak dalam satu periode.
class TopProduct {
  const TopProduct({required this.productId, required this.name, required this.unit, required this.quantity});

  final String productId;
  final String name;
  final String unit;
  final double quantity;
}

/// Status stok per kategori: berapa barang yang aman, menipis, dan habis.
class CategoryHealth {
  const CategoryHealth({
    required this.category,
    required this.totalProducts,
    required this.safeProducts,
    required this.lowProducts,
    required this.emptyProducts,
  });

  final ProductCategory category;
  final int totalProducts;
  final int safeProducts;
  final int lowProducts;
  final int emptyProducts;

  double get safeRatio => totalProducts == 0 ? 0 : safeProducts / totalProducts;

  /// Barang yang perlu perhatian (menipis + habis).
  int get attentionProducts => lowProducts + emptyProducts;
}

/// Ringkasan angka untuk Beranda dan Laporan.
class StockSummary {
  const StockSummary({
    required this.totalProducts,
    required this.lowCount,
    required this.emptyCount,
    required this.inventoryValue,
    required this.potentialProfit,
  });

  final int totalProducts;
  final int lowCount;
  final int emptyCount;
  final double inventoryValue;
  final double potentialProfit;

  static const empty = StockSummary(
    totalProducts: 0,
    lowCount: 0,
    emptyCount: 0,
    inventoryValue: 0,
    potentialProfit: 0,
  );
}

/// Mutasi beserta harga yang dipakai untuk menilainya dan dampak uangnya.
class PricedMovement {
  const PricedMovement({
    required this.movement,
    required this.buyPrice,
    required this.sellPrice,
    required this.money,
  });

  final StockMovement movement;
  final int buyPrice;
  final int sellPrice;
  final MovementMoney money;
}
