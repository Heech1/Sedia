import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../datasources/local/app_database.dart';
import '../datasources/local/category_local_source.dart';
import '../models/enums.dart';
import '../models/product_category.dart';

/// Satu pintu untuk data kategori.
class CategoryRepository {
  CategoryRepository(this._database, this._local);

  final AppDatabase _database;
  final CategoryLocalSource _local;
  static const Uuid _uuid = Uuid();

  Stream<String> get changes => _database.changesOf({Tables.categories});

  Future<List<ProductCategory>> getAll() => _local.getActive();

  Future<ProductCategory?> getById(String id) => _local.findById(id);

  /// Jumlah barang per kategori (untuk halaman Kategori).
  Future<Map<String, int>> usageCounts() => _local.usageCounts();

  Future<ProductCategory> create({
    required String name,
    required String iconKey,
    required int colorIndex,
  }) async {
    await _ensureUniqueName(name);
    final now = DateTime.now();
    final category = ProductCategory(
      id: _uuid.v4(),
      name: name.trim(),
      iconKey: iconKey,
      colorIndex: colorIndex,
      createdAt: now,
      updatedAt: now,
    );
    await _local.upsert(category);
    _database.notify([Tables.categories]);
    return category;
  }

  Future<ProductCategory> update(ProductCategory category) async {
    await _ensureUniqueName(category.name, excludeId: category.id);
    final updated = category.copyWith(
      name: category.name.trim(),
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );
    await _local.upsert(updated);
    _database.notify([Tables.categories]);
    return updated;
  }

  /// Kategori yang masih dipakai barang tidak boleh dihapus.
  Future<void> delete(ProductCategory category) async {
    final used = await _local.usageCount(category.id);
    if (used > 0) {
      throw AppException('Kategori masih dipakai $used barang. Pindahkan barangnya dulu.');
    }
    await _local.upsert(
      category.copyWith(isDeleted: true, updatedAt: DateTime.now(), syncStatus: SyncStatus.pending),
    );
    _database.notify([Tables.categories]);
  }

  /// Isi kategori bawaan sembako untuk akun yang belum punya kategori.
  Future<void> seedDefaultsIfEmpty() async {
    if (await _local.activeCount() > 0) return;
    final now = DateTime.now();
    final defaults = AppConstants.defaultCategories.indexed;
    for (final (index, (name, icon)) in defaults) {
      final createdAt = now.add(Duration(milliseconds: index));
      await _local.upsert(
        ProductCategory(
          id: _uuid.v4(),
          name: name,
          iconKey: icon,
          colorIndex: index,
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
      );
    }
    _database.notify([Tables.categories]);
  }

  Future<void> _ensureUniqueName(String name, {String? excludeId}) async {
    if (await _local.nameExists(name, excludeId: excludeId)) {
      throw const AppException('Nama kategori sudah ada.');
    }
  }
}
