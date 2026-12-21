import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../datasources/local/app_database.dart';
import '../datasources/local/movement_local_source.dart';
import '../datasources/local/product_local_source.dart';
import '../models/enums.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';

/// Data masukan form barang (tanpa id dan waktu).
class ProductInput {
  const ProductInput({
    required this.name,
    required this.categoryId,
    required this.unit,
    required this.buyPrice,
    required this.sellPrice,
    required this.minStock,
    this.barcode,
    this.note,
    this.imageBase64,
  });

  final String name;
  final String? barcode;
  final String categoryId;
  final String unit;
  final int buyPrice;
  final int sellPrice;
  final double minStock;
  final String? note;
  final String? imageBase64;
}

/// Satu pintu untuk data barang: validasi keunikan, CRUD, dan stok awal.
///
/// Stok tidak diubah lewat repository ini setelah barang dibuat —
/// perubahan stok selalu lewat [MovementRepository] agar riwayat tercatat.
class ProductRepository {
  ProductRepository(this._database, this._products, this._movements);

  final AppDatabase _database;
  final ProductLocalSource _products;
  final MovementLocalSource _movements;
  static const Uuid _uuid = Uuid();

  Stream<String> get changes => _database.changesOf({Tables.products});

  Future<List<Product>> getAll({String? query, String? categoryId}) =>
      _products.getActive(query: query, categoryId: categoryId);

  Future<Product?> getById(String id) => _products.findById(id);

  /// Pilihan satuan: bawaan aplikasi + satuan buatan pengguna yang sudah dipakai.
  Future<List<String>> unitOptions() async => mergeUnits(AppConstants.units, await _products.usedUnits());

  /// Gabungkan tanpa duplikat (tidak peka huruf besar/kecil); bawaan di atas.
  static List<String> mergeUnits(List<String> defaults, List<String> used) {
    final seen = defaults.map((u) => u.toLowerCase()).toSet();
    return [...defaults, ...used.where((u) => seen.add(u.toLowerCase()))];
  }

  Future<Product?> getByBarcode(String barcode) => _products.findByBarcode(barcode);

  Future<List<Product>> getNeedingRestock({int? limit}) => _products.getNeedingRestock(limit: limit);

  /// Buat barang baru. Bila [initialStock] > 0, dicatat sebagai mutasi
  /// "Stok awal" dalam transaksi yang sama.
  Future<Product> create(ProductInput input, {required double initialStock}) async {
    await _ensureUniqueBarcode(input.barcode);
    if (initialStock < 0) throw const AppException('Stok awal tidak boleh negatif.');

    final now = DateTime.now();
    final product = Product(
      id: _uuid.v4(),
      name: input.name.trim(),
      barcode: _clean(input.barcode),
      categoryId: input.categoryId,
      unit: input.unit,
      buyPrice: input.buyPrice,
      sellPrice: input.sellPrice,
      stock: initialStock,
      minStock: input.minStock,
      note: _clean(input.note),
      imageBase64: input.imageBase64,
      createdAt: now,
      updatedAt: now,
    );

    await _database.db.transaction((txn) async {
      await _products.upsert(product, txn: txn);
      if (initialStock > 0) {
        await _movements.upsert(
          StockMovement(
            id: _uuid.v4(),
            productId: product.id,
            productName: product.name,
            unit: product.unit,
            type: MovementType.initial,
            reason: MovementReason.initial,
            quantity: initialStock,
            stockBefore: 0,
            stockAfter: initialStock,
            buyPrice: product.buyPrice,
            sellPrice: product.sellPrice,
            createdAt: now,
            updatedAt: now,
          ),
          txn: txn,
        );
      }
    });
    _database.notify([Tables.products, Tables.movements]);
    return product;
  }

  /// Ubah data barang (kecuali stok).
  Future<Product> update(Product current, ProductInput input) async {
    await _ensureUniqueBarcode(input.barcode, excludeId: current.id);
    final barcode = _clean(input.barcode);
    final updated = current.copyWith(
      name: input.name.trim(),
      barcode: barcode,
      clearBarcode: barcode == null,
      categoryId: input.categoryId,
      unit: input.unit,
      buyPrice: input.buyPrice,
      sellPrice: input.sellPrice,
      minStock: input.minStock,
      note: _clean(input.note) ?? '',
      imageBase64: input.imageBase64,
      clearImage: input.imageBase64 == null,
      // Batas minimum berubah → izinkan notifikasi lagi bila stok kembali aman.
      lowStockNotified: current.lowStockNotified && current.stock <= input.minStock,
      updatedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );
    await _products.upsert(updated);
    _database.notify([Tables.products]);
    return updated;
  }

  /// Hapus lunak barang. Bawaannya riwayat mutasi tetap utuh (laporan
  /// penjualan lama tidak berubah); [withHistory] ikut menghapus riwayatnya,
  /// untuk barang yang salah input.
  Future<void> delete(Product product, {bool withHistory = false}) async {
    await _database.db.transaction((txn) async {
      await _products.upsert(
        product.copyWith(isDeleted: true, updatedAt: DateTime.now(), syncStatus: SyncStatus.pending),
        txn: txn,
      );
      if (withHistory) await _movements.softDeleteByProduct(product.id, txn: txn);
    });
    _database.notify([Tables.products, if (withHistory) Tables.movements]);
  }

  /// Hapus riwayat barang yang sudah dihapus sebelumnya (sisa barang salah input).
  Future<void> deleteLeftoverHistory(String productId) async {
    final product = await _products.findById(productId);
    if (product == null || !product.isDeleted) {
      throw const AppException('Riwayat hanya bisa dihapus untuk barang yang sudah dihapus.');
    }
    await _movements.softDeleteByProduct(productId);
    _database.notify([Tables.movements]);
  }

  Future<int> historyCount(String productId) => _movements.countByProduct(productId);

  Future<void> _ensureUniqueBarcode(String? barcode, {String? excludeId}) async {
    final value = _clean(barcode);
    if (value == null) return;
    if (await _products.barcodeExists(value, excludeId: excludeId)) {
      throw const AppException('Barcode sudah dipakai barang lain.');
    }
  }

  String? _clean(String? text) {
    final trimmed = text?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
