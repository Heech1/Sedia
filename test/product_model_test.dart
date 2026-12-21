import 'package:flutter_test/flutter_test.dart';
import 'package:sedia/app/data/models/enums.dart';
import 'package:sedia/app/data/models/product.dart';

Product _product({double stock = 10, double minStock = 5}) => Product(
  id: 'p1',
  name: 'Beras 5 kg',
  categoryId: 'c1',
  unit: 'karung',
  buyPrice: 60000,
  sellPrice: 68000,
  stock: stock,
  minStock: minStock,
  barcode: '8991234567890',
  createdAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
  updatedAt: DateTime.fromMillisecondsSinceEpoch(1700000500000),
);

void main() {
  group('Product.status', () {
    test('aman, menipis, habis', () {
      expect(_product().status, StockStatus.safe);
      expect(_product(stock: 5).status, StockStatus.low);
      expect(_product(stock: 0).status, StockStatus.empty);
    });

    test('saran kulakan = 2× minimum dikurangi stok', () {
      expect(_product(stock: 3).suggestedRestock, 7);
      expect(_product(stock: 20).suggestedRestock, 0);
    });

    test('margin dan nilai stok', () {
      final p = _product();
      expect(p.margin, 8000);
      expect(p.stockValue, 600000);
    });
  });

  group('Serialisasi', () {
    test('toDb → fromDb menghasilkan data yang sama', () {
      final original = _product();
      final restored = Product.fromDb(original.toDb());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.barcode, original.barcode);
      expect(restored.stock, original.stock);
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.syncStatus, original.syncStatus);
    });

    test('toFirestore → fromFirestore menghasilkan data yang sama', () {
      final original = _product();
      final restored = Product.fromFirestore(original.id, Map<String, dynamic>.from(original.toFirestore()));
      expect(restored.name, original.name);
      expect(restored.sellPrice, original.sellPrice);
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.syncStatus, SyncStatus.synced);
    });
  });
}
