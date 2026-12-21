import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../services/stock_calculator.dart';
import '../datasources/local/app_database.dart';
import '../datasources/local/movement_local_source.dart';
import '../datasources/local/product_local_source.dart';
import '../models/enums.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';

/// Hasil pencatatan mutasi: barang setelah diperbarui + catatan mutasinya.
class MovementResult {
  const MovementResult({required this.product, required this.movement});

  final Product product;
  final StockMovement movement;
}

/// Satu pintu untuk mutasi stok dan riwayatnya.
class MovementRepository {
  MovementRepository(this._database, this._movements, this._products);

  final AppDatabase _database;
  final MovementLocalSource _movements;
  final ProductLocalSource _products;
  static const Uuid _uuid = Uuid();

  Stream<String> get changes => _database.changesOf({Tables.movements});

  /// Catat mutasi dan perbarui stok barang dalam **satu transaksi**,
  /// sehingga stok dan riwayat tidak pernah selisih.
  ///
  /// Untuk [MovementType.adjust], [input] adalah stok fisik hasil hitung.
  Future<MovementResult> record({
    required String productId,
    required MovementType type,
    required MovementReason reason,
    required double input,
    String? note,
  }) async {
    late MovementResult result;
    await _database.db.transaction((txn) async {
      final rows = await txn.query(
        Tables.products,
        where: 'id = ? AND is_deleted = 0',
        whereArgs: [productId],
        limit: 1,
      );
      if (rows.isEmpty) throw const AppException('Barang tidak ditemukan.');
      final product = Product.fromDb(rows.first);

      final calc = StockCalculator.apply(
        current: product.stock,
        type: type,
        input: input,
        unit: product.unit,
      );

      final now = DateTime.now();
      final updated = product.copyWith(stock: calc.after, updatedAt: now, syncStatus: SyncStatus.pending);
      final trimmedNote = note?.trim();
      final movement = StockMovement(
        id: _uuid.v4(),
        productId: product.id,
        productName: product.name,
        unit: product.unit,
        type: type,
        reason: reason,
        quantity: calc.quantity,
        stockBefore: calc.before,
        stockAfter: calc.after,
        note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
        buyPrice: product.buyPrice,
        sellPrice: product.sellPrice,
        createdAt: now,
        updatedAt: now,
      );

      await _products.upsert(updated, txn: txn);
      await _movements.upsert(movement, txn: txn);
      result = MovementResult(product: updated, movement: movement);
    });
    _database.notify([Tables.products, Tables.movements]);
    return result;
  }

  Future<List<StockMovement>> getHistory({
    MovementType? type,
    String? productId,
    String? categoryId,
    String? search,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) => _movements.query(
    type: type,
    productId: productId,
    categoryId: categoryId,
    search: search,
    from: from,
    to: to,
    limit: limit,
  );

  Future<StockMovement?> getById(String id) => _movements.findById(id);
}
