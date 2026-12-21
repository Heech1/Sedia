import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sedia/app/core/errors/app_exception.dart';
import 'package:sedia/app/data/models/enums.dart';
import 'package:sedia/app/services/stock_calculator.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('StockCalculator', () {
    test('barang masuk menambah stok', () {
      final r = StockCalculator.apply(current: 10, type: MovementType.stockIn, input: 5);
      expect(r.before, 10);
      expect(r.after, 15);
      expect(r.quantity, 5);
    });

    test('barang keluar mengurangi stok', () {
      final r = StockCalculator.apply(current: 10, type: MovementType.stockOut, input: 4);
      expect(r.after, 6);
    });

    test('barang keluar ditolak bila stok tidak cukup', () {
      expect(
        () => StockCalculator.apply(current: 3, type: MovementType.stockOut, input: 5, unit: 'pcs'),
        throwsA(isA<AppException>().having((e) => e.message, 'message', contains('Stok tidak cukup'))),
      );
    });

    test('jumlah nol atau negatif ditolak', () {
      expect(
        () => StockCalculator.apply(current: 3, type: MovementType.stockIn, input: 0),
        throwsA(isA<AppException>()),
      );
      expect(
        () => StockCalculator.apply(current: 3, type: MovementType.stockOut, input: -1),
        throwsA(isA<AppException>()),
      );
    });

    test('penyesuaian memakai stok fisik dan mencatat selisih', () {
      final r = StockCalculator.apply(current: 12, type: MovementType.adjust, input: 9);
      expect(r.after, 9);
      expect(r.quantity, 3);
    });

    test('penyesuaian dengan nilai sama ditolak', () {
      expect(
        () => StockCalculator.apply(current: 7, type: MovementType.adjust, input: 7),
        throwsA(isA<AppException>()),
      );
    });

    test('desimal dibulatkan 3 angka (barang curah dalam kg)', () {
      final r = StockCalculator.apply(current: 0.1, type: MovementType.stockIn, input: 0.2);
      expect(r.after, 0.3);
    });
  });
}
