import 'package:sqflite/sqflite.dart';

import '../../models/enums.dart';
import '../../models/report_models.dart';
import '../../models/stock_movement.dart';
import 'app_database.dart';
import 'syncable_local_source.dart';

/// Akses tabel `movements` di SQLite, termasuk query agregat untuk laporan.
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

  /// Total masuk & keluar per hari sejak [from]. Hari tanpa mutasi bernilai 0.
  Future<List<DailyFlow>> dailyFlow({required DateTime from, required int days}) async {
    final rows = await db.rawQuery(
      '''
      SELECT created_at, stock_before, stock_after FROM $table
      WHERE created_at >= ? AND type != ? AND is_deleted = 0
      ''',
      [from.millisecondsSinceEpoch, MovementType.initial.value],
    );
    final inByDay = List<double>.filled(days, 0);
    final outByDay = List<double>.filled(days, 0);
    for (final row in rows) {
      final date = DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int);
      final index = DateTime(date.year, date.month, date.day).difference(from).inDays;
      if (index < 0 || index >= days) continue;
      final delta = (row['stock_after']! as num) - (row['stock_before']! as num);
      if (delta >= 0) {
        inByDay[index] += delta;
      } else {
        outByDay[index] += -delta;
      }
    }
    return List.generate(
      days,
      (i) => DailyFlow(
        date: from.add(Duration(days: i)),
        inQty: inByDay[i],
        outQty: outByDay[i],
      ),
    );
  }

  /// Barang paling laku sejak [from]: jumlah terjual dikurangi retur
  /// pelanggan, sejalan dengan perhitungan omzet.
  Future<List<TopProduct>> topSold({required DateTime from, int limit = 5}) async {
    final rows = await db.rawQuery(
      '''
      SELECT product_id, product_name, unit,
        SUM(CASE WHEN reason = ? THEN quantity ELSE -quantity END) AS total
      FROM $table
      WHERE created_at >= ? AND is_deleted = 0
        AND ((type = ? AND reason = ?) OR (type = ? AND reason = ?))
      GROUP BY product_id
      HAVING total > 0
      ORDER BY total DESC
      LIMIT ?
      ''',
      [
        MovementReason.sold.value,
        from.millisecondsSinceEpoch,
        MovementType.stockOut.value,
        MovementReason.sold.value,
        MovementType.stockIn.value,
        MovementReason.customerReturn.value,
        limit,
      ],
    );
    return rows
        .map(
          (row) => TopProduct(
            productId: row['product_id']! as String,
            name: row['product_name']! as String,
            unit: row['unit'] as String? ?? 'pcs',
            quantity: (row['total']! as num).toDouble(),
          ),
        )
        .toList();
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
