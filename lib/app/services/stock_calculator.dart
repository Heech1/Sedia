import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../data/models/enums.dart';

/// Hasil perhitungan satu mutasi stok.
class StockCalculation {
  const StockCalculation({required this.before, required this.after, required this.quantity});

  final double before;
  final double after;

  /// Jumlah yang dicatat (selalu positif).
  final double quantity;
}

/// Aturan bisnis perubahan stok — murni (tanpa Flutter/database),
/// sehingga mudah diuji dengan unit test.
abstract final class StockCalculator {
  /// Hitung stok sesudah mutasi.
  ///
  /// - **Masuk / stok awal**: stok + jumlah.
  /// - **Keluar**: stok − jumlah; ditolak jika stok tidak cukup.
  /// - **Penyesuaian**: [input] adalah stok fisik hasil hitung;
  ///   jumlah yang dicatat adalah selisihnya.
  static StockCalculation apply({
    required double current,
    required MovementType type,
    required double input,
    String unit = '',
  }) {
    if (input.isNaN || input.isInfinite) {
      throw const AppException('Jumlah tidak valid.');
    }
    switch (type) {
      case MovementType.initial:
      case MovementType.stockIn:
        if (input <= 0) throw const AppException('Jumlah harus lebih dari 0.');
        return StockCalculation(before: current, after: _round(current + input), quantity: input);
      case MovementType.stockOut:
        if (input <= 0) throw const AppException('Jumlah harus lebih dari 0.');
        if (input > current) {
          throw AppException('Stok tidak cukup. Sisa stok ${Formatters.quantity(current)} $unit.'.trim());
        }
        return StockCalculation(before: current, after: _round(current - input), quantity: input);
      case MovementType.adjust:
        if (input < 0) throw const AppException('Stok fisik tidak boleh negatif.');
        if (input == current) {
          throw const AppException('Stok fisik sama dengan stok tercatat. Tidak ada perubahan.');
        }
        return StockCalculation(
          before: current,
          after: _round(input),
          quantity: _round((input - current).abs()),
        );
    }
  }

  /// Hindari angka seperti 2.9999999 akibat pecahan desimal.
  static double _round(double value) => (value * 1000).roundToDouble() / 1000;
}
