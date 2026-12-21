import 'package:flutter_test/flutter_test.dart';
import 'package:sedia/app/data/models/enums.dart';
import 'package:sedia/app/data/models/stock_movement.dart';
import 'package:sedia/app/data/repositories/product_repository.dart';
import 'package:sedia/app/modules/products/widgets/unit_picker.dart';
import 'package:sedia/app/services/money_calculator.dart';
import 'package:sedia/app/services/share_service.dart';

final _now = DateTime(2026, 12, 21);

StockMovement _m(MovementType type, MovementReason reason, double before, double after) => StockMovement(
  id: 'm',
  productId: 'p',
  productName: 'Beras',
  unit: 'kg',
  type: type,
  reason: reason,
  quantity: (after - before).abs(),
  stockBefore: before,
  stockAfter: after,
  createdAt: _now,
  updatedAt: _now,
);

MovementMoney _value(StockMovement m) => MovementMoney.of(m, buy: 10000, sell: 12000);

void main() {
  group('Nilai uang mutasi', () {
    test('terjual: omzet harga jual, modal harga beli', () {
      final money = _value(_m(MovementType.stockOut, MovementReason.sold, 10, 7));
      expect(money.revenue, 36000);
      expect(money.cost, 30000);
      expect(money.profit, 6000);
    });

    test('rusak dan kedaluwarsa dihitung rugi sebesar harga beli', () {
      expect(_value(_m(MovementType.stockOut, MovementReason.damaged, 10, 8)).profit, -20000);
      expect(_value(_m(MovementType.stockOut, MovementReason.expired, 10, 9)).loss, 10000);
    });

    test('dipakai sendiri mengurangi untung, tapi terpisah dari kerugian', () {
      final money = _value(_m(MovementType.stockOut, MovementReason.ownUse, 10, 9));
      expect(money.loss, 0);
      expect(money.ownUse, 10000);
      expect(money.profit, -10000);
    });

    test('retur pelanggan membatalkan penjualan', () {
      final sold = _value(_m(MovementType.stockOut, MovementReason.sold, 10, 8));
      final returned = _value(_m(MovementType.stockIn, MovementReason.customerReturn, 8, 9));
      expect((sold + returned).revenue, 12000);
      expect((sold + returned).profit, 2000);
    });

    test('kulakan adalah belanja, bukan pengurang untung', () {
      final money = _value(_m(MovementType.stockIn, MovementReason.restock, 0, 5));
      expect(money.purchase, 50000);
      expect(money.profit, 0);
    });

    test('koreksi: stok kurang = rugi, stok lebih = untung', () {
      expect(_value(_m(MovementType.adjust, MovementReason.correction, 10, 8)).profit, -20000);
      expect(_value(_m(MovementType.adjust, MovementReason.correction, 10, 11)).profit, 10000);
    });

    test('stok awal tidak memengaruhi uang', () {
      final money = _value(_m(MovementType.initial, MovementReason.initial, 0, 50));
      expect(money.profit, 0);
      expect(money.purchase, 0);
    });
  });

  group('Satuan', () {
    test('satuan buatan pengguna ditambahkan tanpa duplikat', () {
      expect(ProductRepository.mergeUnits(['pcs', 'kg'], ['KG', 'ikat', 'pcs']), ['pcs', 'kg', 'ikat']);
    });

    test('ketikan satuan dirapikan', () {
      expect(UnitPicker.normalize('  Lusin   Besar '), 'lusin besar');
    });
  });

  test('harga saat mutasi ikut tersimpan', () {
    final m = StockMovement(
      id: 'm',
      productId: 'p',
      productName: 'Beras',
      unit: 'kg',
      type: MovementType.stockOut,
      reason: MovementReason.sold,
      quantity: 1,
      stockBefore: 2,
      stockAfter: 1,
      buyPrice: 10000,
      sellPrice: 12000,
      createdAt: _now,
      updatedAt: _now,
    );
    expect(StockMovement.fromDb(m.toDb()).sellPrice, 12000);
    expect(StockMovement.fromFirestore('m', m.toFirestore()).buyPrice, 10000);
    expect(StockMovement.fromFirestore('m', const {}).buyPrice, isNull);
  });

  test('CSV diawali judul kolom, tanpa karakter BOM', () {
    final text = ShareService.csvText([
      ['Waktu', 'Barang'],
      ['20 Des 2026', 'Beras'],
    ]);
    expect(text.startsWith('Waktu'), isTrue);
    expect(text.contains('\uFEFF'), isFalse);
  });
}
