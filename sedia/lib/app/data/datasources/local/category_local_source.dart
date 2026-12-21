import '../../models/product_category.dart';
import 'app_database.dart';
import 'syncable_local_source.dart';

/// Akses tabel `categories` di SQLite.
class CategoryLocalSource extends SyncableLocalSource<ProductCategory> {
  CategoryLocalSource(super.database);

  @override
  String get table => Tables.categories;

  @override
  ProductCategory fromDb(Map<String, Object?> row) => ProductCategory.fromDb(row);

  @override
  Map<String, Object?> toDb(ProductCategory item) => item.toDb();

  @override
  String idOf(ProductCategory item) => item.id;

  @override
  DateTime updatedAtOf(ProductCategory item) => item.updatedAt;

  Future<List<ProductCategory>> getActive() async {
    final rows = await db.query(table, where: 'is_deleted = 0', orderBy: 'created_at ASC');
    return rows.map(fromDb).toList();
  }

  Future<int> activeCount() async {
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM $table WHERE is_deleted = 0');
    return (result.first['c'] as int?) ?? 0;
  }

  /// Jumlah barang aktif per kategori, dalam satu query.
  Future<Map<String, int>> usageCounts() async {
    final rows = await db.rawQuery(
      'SELECT category_id, COUNT(*) AS c FROM ${Tables.products} '
      'WHERE is_deleted = 0 GROUP BY category_id',
    );
    return {for (final r in rows) r['category_id']! as String: (r['c'] as int?) ?? 0};
  }

  /// Jumlah barang aktif yang memakai kategori ini.
  Future<int> usageCount(String categoryId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM ${Tables.products} '
      'WHERE category_id = ? AND is_deleted = 0',
      [categoryId],
    );
    return (result.first['c'] as int?) ?? 0;
  }

  Future<bool> nameExists(String name, {String? excludeId}) async {
    final rows = await db.query(
      table,
      columns: ['id'],
      where: 'LOWER(name) = LOWER(?) AND is_deleted = 0 AND id != ?',
      whereArgs: [name.trim(), excludeId ?? ''],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
