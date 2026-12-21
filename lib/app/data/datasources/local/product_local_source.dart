import '../../models/product.dart';
import 'app_database.dart';
import 'syncable_local_source.dart';

/// Akses tabel `products` di SQLite.
class ProductLocalSource extends SyncableLocalSource<Product> {
  ProductLocalSource(super.database);

  @override
  String get table => Tables.products;

  @override
  Product fromDb(Map<String, Object?> row) => Product.fromDb(row);

  @override
  Map<String, Object?> toDb(Product item) => item.toDb();

  @override
  String idOf(Product item) => item.id;

  @override
  DateTime updatedAtOf(Product item) => item.updatedAt;

  /// Penanda notifikasi hanya berlaku di perangkat ini.
  @override
  Product keepLocalFields(Product remote, Product local) =>
      remote.copyWith(lowStockNotified: local.lowStockNotified);

  /// Semua barang aktif, bisa difilter nama/barcode dan kategori.
  Future<List<Product>> getActive({String? query, String? categoryId}) async {
    final where = <String>['is_deleted = 0'];
    final args = <Object?>[];
    if (query != null && query.trim().isNotEmpty) {
      where.add('(LOWER(name) LIKE ? OR barcode LIKE ?)');
      final like = '%${query.trim().toLowerCase()}%';
      args
        ..add(like)
        ..add(like);
    }
    if (categoryId != null) {
      where.add('category_id = ?');
      args.add(categoryId);
    }
    final rows = await db.query(
      table,
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(fromDb).toList();
  }

  Future<Product?> findByBarcode(String barcode) async {
    final rows = await db.query(
      table,
      where: 'barcode = ? AND is_deleted = 0',
      whereArgs: [barcode.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : fromDb(rows.first);
  }

  Future<bool> barcodeExists(String barcode, {String? excludeId}) async {
    final rows = await db.query(
      table,
      columns: ['id'],
      where: 'barcode = ? AND is_deleted = 0 AND id != ?',
      whereArgs: [barcode.trim(), excludeId ?? ''],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Satuan yang sudah dipakai barang aktif (termasuk satuan buatan pengguna).
  Future<List<String>> usedUnits() async {
    final rows = await db.rawQuery(
      'SELECT DISTINCT unit FROM $table WHERE is_deleted = 0 ORDER BY unit COLLATE NOCASE',
    );
    return rows.map((row) => row['unit']! as String).toList();
  }
}
