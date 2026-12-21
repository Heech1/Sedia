import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/product.dart';
import '../../../data/models/product_category.dart';
import '../../../data/models/stock_movement.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/movement_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/app_feedback.dart';
import '../../shared/auto_reload_mixin.dart';

/// Detail satu barang: info, posisi stok, dan riwayat mutasinya.
class ProductDetailController extends GetxController with StateMixin<Product>, AutoReloadMixin {
  ProductDetailController(this._products, this._movements, this._categories);

  final ProductRepository _products;
  final MovementRepository _movements;
  final CategoryRepository _categories;

  late final String productId;
  final Rxn<ProductCategory> category = Rxn<ProductCategory>();
  final RxList<StockMovement> recentMovements = <StockMovement>[].obs;

  /// Sisa riwayat milik barang yang sudah dihapus (0 bila tidak ada).
  final RxInt leftoverHistoryCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    productId = Get.arguments as String;
    change(null, status: RxStatus.loading());
    reloadOn([_products.changes, _movements.changes], load);
    load();
  }

  Future<void> load() async {
    try {
      final product = await _products.getById(productId);
      if (product == null || product.isDeleted) {
        leftoverHistoryCount.value = product == null ? 0 : await _products.historyCount(productId);
        change(null, status: RxStatus.empty());
        return;
      }
      category.value = await _categories.getById(product.categoryId);
      recentMovements.assignAll(await _movements.getHistory(productId: productId, limit: 10));
      change(product, status: RxStatus.success());
    } catch (error) {
      change(null, status: RxStatus.error(AppException.from(error).message));
    }
  }

  void recordMovement(MovementType type) =>
      Get.toNamed<void>(Routes.movementForm, arguments: {'productId': productId, 'type': type});

  void edit() {
    final product = state;
    if (product != null) Get.toNamed<void>(Routes.productForm, arguments: product);
  }

  Future<void> delete() async {
    final product = state;
    if (product == null) return;
    const message = 'Barang hilang dari daftar. Riwayat stoknya tetap disimpan untuk laporan.';
    final hasHistory = recentMovements.isNotEmpty;
    final choice = hasHistory
        ? await AppDialogs.confirmWithOption(
            title: 'Hapus ${product.name}?',
            message: message,
            confirmLabel: 'Hapus',
            optionLabel: 'Hapus juga riwayat stoknya',
            optionHint: 'Untuk barang yang salah input. Riwayat yang dihapus tidak bisa dikembalikan.',
            icon: LucideIcons.trash2,
            isDanger: true,
          )
        : await AppDialogs.confirm(
            title: 'Hapus ${product.name}?',
            message: message,
            confirmLabel: 'Hapus',
            icon: LucideIcons.trash2,
            isDanger: true,
          ).then((ok) => ok ? const ConfirmChoice(optionChecked: false) : null);
    if (choice == null) return;
    try {
      await _products.delete(product, withHistory: choice.optionChecked);
      Get.back<void>();
      AppSnackbar.success(
        choice.optionChecked ? '${product.name} dan riwayatnya dihapus' : '${product.name} dihapus',
      );
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    }
  }

  /// Hapus riwayat yang tertinggal dari barang yang sudah dihapus.
  Future<void> deleteLeftoverHistory() async {
    final count = leftoverHistoryCount.value;
    final confirmed = await AppDialogs.confirm(
      title: 'Hapus riwayatnya?',
      message:
          '$count catatan riwayat barang ini akan hilang dari Riwayat dan laporan. Tidak bisa dikembalikan.',
      confirmLabel: 'Hapus',
      icon: LucideIcons.trash2,
      isDanger: true,
    );
    if (!confirmed) return;
    try {
      await _products.deleteLeftoverHistory(productId);
      Get.back<void>();
      AppSnackbar.success('Riwayat barang dihapus');
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    }
  }
}
