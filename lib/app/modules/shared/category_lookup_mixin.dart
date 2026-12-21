import 'dart:async';

import 'package:get/get.dart';

import '../../data/models/product_category.dart';
import '../../data/repositories/category_repository.dart';

/// Dipakai controller yang perlu menampilkan nama/ikon kategori.
///
/// Memuat semua kategori sekali, lalu otomatis memuat ulang saat kategori
/// berubah — sehingga logika ini tidak ditulis berulang di tiap controller.
mixin CategoryLookupMixin on GetxController {
  final RxList<ProductCategory> categories = <ProductCategory>[].obs;
  final Map<String, ProductCategory> _byId = {};
  StreamSubscription<String>? _categorySub;

  CategoryRepository get categoryRepository => Get.find<CategoryRepository>();

  ProductCategory? categoryOf(String id) => _byId[id];

  Future<void> loadCategories() async {
    final list = await categoryRepository.getAll();
    _byId
      ..clear()
      ..addEntries(list.map((c) => MapEntry(c.id, c)));
    categories.assignAll(list);
  }

  /// Panggil di `onInit`. [onChanged] dijalankan setelah kategori dimuat ulang.
  void watchCategories({void Function()? onChanged}) {
    _categorySub = categoryRepository.changes.listen((_) async {
      await loadCategories();
      onChanged?.call();
    });
  }

  @override
  void onClose() {
    _categorySub?.cancel();
    super.onClose();
  }
}
