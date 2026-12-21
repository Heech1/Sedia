import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/debouncer.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/sync_service.dart';
import '../../shared/auto_reload_mixin.dart';
import '../../shared/category_lookup_mixin.dart';
import '../../scanner/scanner_launcher.dart';

/// Kombinasi filter halaman Barang (urutan, status stok, kategori).
@immutable
class ProductFilter {
  const ProductFilter({this.sort = ProductSort.nameAsc, this.status, this.categoryId});

  final ProductSort sort;
  final StockStatus? status;
  final String? categoryId;

  /// Ada filter yang menyembunyikan barang (urutan tidak termasuk).
  bool get narrowsResults => status != null || categoryId != null;

  /// Jumlah pilihan yang diubah dari bawaan (untuk badge tombol filter).
  int get activeCount =>
      (sort != ProductSort.nameAsc ? 1 : 0) + (status != null ? 1 : 0) + (categoryId != null ? 1 : 0);

  ProductFilter copyWith({
    ProductSort? sort,
    StockStatus? Function()? status,
    String? Function()? categoryId,
  }) => ProductFilter(
    sort: sort ?? this.sort,
    status: status != null ? status() : this.status,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
  );

  @override
  bool operator ==(Object other) =>
      other is ProductFilter &&
      other.sort == sort &&
      other.status == status &&
      other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(sort, status, categoryId);
}

/// Daftar barang dengan pencarian, filter kategori/status, dan urutan.
class ProductListController extends GetxController
    with StateMixin<List<Product>>, CategoryLookupMixin, AutoReloadMixin {
  ProductListController(this._products, this._sync);

  final ProductRepository _products;
  final SyncService _sync;

  final TextEditingController searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(AppConstants.searchDebounce);

  /// Salinan reaktif teks pencarian (untuk tampilan "tidak ditemukan").
  final RxString query = ''.obs;
  final Rx<ProductFilter> filter = const ProductFilter().obs;

  /// Jumlah semua barang aktif (tanpa filter) untuk judul halaman.
  final RxInt totalCount = 0.obs;

  bool get hasActiveFilter => query.value.isNotEmpty || filter.value.narrowsResults;

  /// Ringkasan filter aktif, mis. "Nama A–Z · Menipis · Minuman".
  String get filterSummary {
    final f = filter.value;
    return [
      f.sort.label,
      f.status?.label ?? 'Semua status',
      if (f.categoryId != null) categoryOf(f.categoryId!)?.name ?? 'Kategori',
    ].join(' · ');
  }

  @override
  void onInit() {
    super.onInit();
    change(null, status: RxStatus.loading());
    reloadOn([_products.changes], load);
    watchCategories(onChanged: load);
    load();
  }

  Future<void> load() async {
    try {
      if (categories.isEmpty) await loadCategories();
      final all = await _products.getAll(query: searchController.text);
      totalCount.value = searchController.text.isEmpty ? all.length : totalCount.value;
      final filtered = _applyFilters(all);
      change(filtered, status: filtered.isEmpty ? RxStatus.empty() : RxStatus.success());
    } catch (error) {
      change(null, status: RxStatus.error(AppException.from(error).message));
    }
  }

  List<Product> _applyFilters(List<Product> items) {
    final f = filter.value;
    final category = f.categoryId;
    final status = f.status;
    final result = items.where((p) {
      if (category != null && p.categoryId != category) return false;
      if (status != null && p.status != status) return false;
      return true;
    }).toList();

    switch (f.sort) {
      case ProductSort.nameAsc:
        result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case ProductSort.stockAsc:
        result.sort((a, b) => a.stockLevel.compareTo(b.stockLevel));
      case ProductSort.recentlyUpdated:
        result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return result;
  }

  void onSearchChanged(String text) {
    query.value = text.trim();
    _searchDebouncer.run(load);
  }

  /// Scan barcode lalu cari barangnya di daftar.
  Future<void> scanToSearch() async {
    final code = await pickBarcode();
    if (code == null || code.isEmpty) return;
    searchController.text = code;
    query.value = code;
    await load();
  }

  void applyFilter(ProductFilter value) {
    if (value == filter.value) return;
    filter.value = value;
    load();
  }

  void clearFilters() {
    searchController.clear();
    query.value = '';
    filter.value = const ProductFilter();
    load();
  }

  Future<void> refreshData() async {
    await _sync.syncNow();
    await load();
  }

  void openDetail(Product product) => Get.toNamed<void>(Routes.productDetail, arguments: product.id);

  void addProduct() => Get.toNamed<void>(Routes.productForm);

  @override
  void onClose() {
    _searchDebouncer.dispose();
    searchController.dispose();
    super.onClose();
  }
}
