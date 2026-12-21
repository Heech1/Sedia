import 'package:sqflite/sqflite.dart';

import '../../models/enums.dart';
import '../../models/stock_movement.dart';
import 'app_database.dart';
import 'syncable_local_source.dart';

/// Akses tabel `movements` di SQLite.
class MovementLocalSource extends SyncableLocalSource<StockMovement> {
  MovementLocalSource(super.database);

  @override
  String get table => Tables.movements;

  @override
  StockMovement fromDb(Map<String, Object?> row) => StockMovement.fromDb(row);

  @override
  Map<String, Object?> toDb(StockMovement item) => item.toDb();

  @override
  String idOf(StockMovement item) => item.id;

  @override
  DateTime updatedAtOf(StockMovement item) => item.updatedAt;

  /// Riwayat mutasi dengan filter opsional.
  ///
  /// - [categoryId]: hanya barang dari kategori itu.
  /// - [search]: cocok dengan nama barang (sebagian) atau barcode (persis).
  Future<List<StockMovement>> query({
    MovementType? type,
    String? productId,
    String? categoryId,
    String? search,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final where = <String>['is_deleted = 0'];
    final args = <Object?>[];
    if (categoryId != null) {
      where.add('product_id IN (SELECT id FROM ${Tables.products} WHERE category_id = ?)');
      args.add(categoryId);
    }
    final keyword = search?.trim() ?? '';
    if (keyword.isNotEmpty) {
      where.add(
        r"(product_name LIKE ? ESCAPE '\' "
        'OR product_id IN (SELECT id FROM ${Tables.products} WHERE barcode = ?))',
      );
      args
        ..add('%${_escapeLike(keyword)}%')
        ..add(keyword);
    }
    if (type != null) {
      where.add('type = ?');
      args.add(type.value);
    }
    if (productId != null) {
      where.add('product_id = ?');
      args.add(productId);
    }
    if (from != null) {
      where.add('created_at >= ?');
      args.add(from.millisecondsSinceEpoch);
    }
    if (to != null) {
      where.add('created_at < ?');
      args.add(to.millisecondsSinceEpoch);
    }
    final rows = await db.query(
      table,
      where: where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(fromDb).toList();
  }

  /// Jumlah catatan riwayat (yang belum dihapus) milik satu barang.
  Future<int> countByProduct(String productId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM $table WHERE product_id = ? AND is_deleted = 0',
      [productId],
    );
    return (result.first['c'] as int?) ?? 0;
  }

  /// Hapus lunak semua riwayat satu barang. Ditandai `pending` agar
  /// penghapusannya ikut terkirim ke Firestore dan perangkat lain.
  Future<int> softDeleteByProduct(String productId, {DatabaseExecutor? txn}) {
    return (txn ?? db).update(
      table,
      {
        'is_deleted': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
        'sync_status': SyncStatus.pending.value,
      },
      where: 'product_id = ? AND is_deleted = 0',
      whereArgs: [productId],
    );
  }

  /// Agar `%` dan `_` yang diketik pengguna dicari apa adanya.
  static String _escapeLike(String value) =>
      value.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
}
