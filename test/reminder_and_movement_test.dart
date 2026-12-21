import 'package:flutter_test/flutter_test.dart';
import 'package:sedia/app/data/models/enums.dart';
import 'package:sedia/app/data/models/product.dart';
import 'package:sedia/app/data/models/stock_movement.dart';
import 'package:sedia/app/services/notification_service.dart';

final _now = DateTime(2026, 12, 20, 7);

Product _product(String name) => Product(
  id: name,
  name: name,
  categoryId: 'c1',
  unit: 'pcs',
  buyPrice: 0,
  sellPrice: 0,
  stock: 1,
  minStock: 5,
  createdAt: _now,
  updatedAt: _now,
);

void main() {
  group('Isi pengingat harian', () {
    test('semua aman: tetap mengingatkan untuk mencatat', () {
      final content = NotificationService.reminderContent(const []);
      expect(content.title, 'Semua stok aman');
      expect(content.body, contains('catat'));
    });

    test('menyebut nama barang yang perlu dikulak', () {
      final content = NotificationService.reminderContent([_product('Beras'), _product('Gula')]);
      expect(content.title, '2 barang perlu dikulak');
      expect(content.body, startsWith('Beras dan Gula.'));
    });

    test('lebih dari tiga barang diringkas', () {
      final content = NotificationService.reminderContent([
        for (final n in ['A', 'B', 'C', 'D', 'E']) _product(n),
      ]);
      expect(content.body, startsWith('A, B, C, dan 2 lainnya.'));
    });
  });

  test('status hapus riwayat ikut tersimpan ke SQLite dan Firestore', () {
    final movement = StockMovement(
      id: 'm1',
      productId: 'p1',
      productName: 'Beras',
      unit: 'liter',
      type: MovementType.stockOut,
      reason: MovementReason.sold,
      quantity: 2,
      stockBefore: 5,
      stockAfter: 3,
      createdAt: _now,
      updatedAt: _now,
      isDeleted: true,
    );
    expect(StockMovement.fromDb(movement.toDb()).isDeleted, isTrue);
    expect(StockMovement.fromFirestore('m1', movement.toFirestore()).isDeleted, isTrue);
    expect(StockMovement.fromFirestore('m1', {'productId': 'p1'}).isDeleted, isFalse);
  });
}
