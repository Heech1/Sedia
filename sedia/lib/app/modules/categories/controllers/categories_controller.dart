import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/product_category.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../widgets/app_feedback.dart';
import '../../shared/auto_reload_mixin.dart';
import '../widgets/category_form_sheet.dart';

/// CRUD kategori barang.
class CategoriesController extends GetxController with StateMixin<List<ProductCategory>>, AutoReloadMixin {
  CategoriesController(this._categories);

  final CategoryRepository _categories;
  final RxMap<String, int> usage = <String, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    change(null, status: RxStatus.loading());
    reloadOn([_categories.changes], load);
    load();
  }

  Future<void> load() async {
    try {
      final items = await _categories.getAll();
      usage.assignAll(await _categories.usageCounts());
      change(items, status: items.isEmpty ? RxStatus.empty() : RxStatus.success());
    } catch (error) {
      change(null, status: RxStatus.error(AppException.from(error).message));
    }
  }

  int usageOf(ProductCategory c) => usage[c.id] ?? 0;

  Future<void> add() async {
    final existing = state ?? const <ProductCategory>[];
    final result = await CategoryFormSheet.show(existing: existing, initialColorIndex: existing.length);
    if (result == null) return;
    await _run(
      () => _categories.create(name: result.name, iconKey: result.iconKey, colorIndex: result.colorIndex),
      'Kategori ${result.name} ditambahkan',
    );
  }

  Future<void> edit(ProductCategory category) async {
    final result = await CategoryFormSheet.show(existing: state ?? const [], category: category);
    if (result == null) return;
    await _run(
      () => _categories.update(
        category.copyWith(name: result.name, iconKey: result.iconKey, colorIndex: result.colorIndex),
      ),
      'Kategori diperbarui',
    );
  }

  Future<void> delete(ProductCategory category) async {
    // Langsung beri tahu bila masih dipakai, tanpa dialog konfirmasi dulu.
    // Repository tetap memeriksa ulang sebagai pengaman.
    final used = usageOf(category);
    if (used > 0) {
      AppSnackbar.error('Kategori masih dipakai $used barang. Pindahkan barangnya dulu.');
      return;
    }
    final confirmed = await AppDialogs.confirm(
      title: 'Hapus kategori ${category.name}?',
      message: 'Kategori ini belum dipakai barang apa pun.',
      confirmLabel: 'Hapus',
      icon: LucideIcons.trash2,
      isDanger: true,
    );
    if (!confirmed) return;
    await _run(() => _categories.delete(category), 'Kategori ${category.name} dihapus');
  }

  Future<void> _run(Future<Object?> Function() action, String successMessage) async {
    try {
      await action();
      AppSnackbar.success(successMessage);
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    }
  }
}
