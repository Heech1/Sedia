import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../services/share_service.dart';
import '../../../widgets/app_feedback.dart';
import '../../shared/auto_reload_mixin.dart';

/// Satu baris daftar kulakan: barang, centang, dan jumlah yang mau dibeli.
class RestockItem {
  RestockItem(this.product)
    : quantityController = TextEditingController(text: Formatters.quantity(product.suggestedRestock)),
      quantity = product.suggestedRestock.obs;

  /// Diperbarui saat data barang berubah; isian jumlah tetap dipertahankan.
  Product product;
  final TextEditingController quantityController;
  final RxDouble quantity;
  final RxBool checked = true.obs;

  void dispose() => quantityController.dispose();
}

/// Daftar kulakan otomatis dari barang menipis/habis, bisa dikirim ke WhatsApp.
class RestockController extends GetxController with StateMixin<List<RestockItem>>, AutoReloadMixin {
  RestockController(this._products, this._share, this._auth);

  final ProductRepository _products;
  final ShareService _share;
  final AuthService _auth;

  List<RestockItem> _items = [];

  /// Jumlah barang tercentang (untuk tombol kirim).
  final RxInt checkedCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    change(null, status: RxStatus.loading());
    reloadOn([_products.changes], load);
    load();
  }

  Future<void> load() async {
    try {
      final products = await _products.getNeedingRestock();
      // Pertahankan isian pengguna untuk barang yang masih ada di daftar.
      final previous = {for (final i in _items) i.product.id: i};
      final next = <RestockItem>[];
      for (final p in products) {
        final old = previous.remove(p.id);
        next.add(old == null ? RestockItem(p) : (old..product = p));
      }
      for (final stale in previous.values) {
        stale.dispose();
      }
      _items = next;
      _recount();
      change(next, status: next.isEmpty ? RxStatus.empty() : RxStatus.success());
    } catch (error) {
      change(null, status: RxStatus.error(AppException.from(error).message));
    }
  }

  void toggle(RestockItem item) {
    item.checked.toggle();
    _recount();
  }

  void _recount() => checkedCount.value = _items.where((i) => i.checked.value).length;

  /// Susun pesan WhatsApp yang rapi.
  String buildMessage() {
    final store = _auth.profile.value?.storeName ?? 'Toko';
    final lines = <String>['*Daftar kulakan $store*', Formatters.date(DateTime.now()), ''];
    var no = 1;
    for (final item in _items.where((i) => i.checked.value && i.quantity.value > 0)) {
      lines.add(
        '$no. ${item.product.name} — ${Formatters.quantity(item.quantity.value)} ${item.product.unit}',
      );
      no++;
    }
    lines
      ..add('')
      ..add('_Dibuat dengan Sedia_');
    return lines.join('\n');
  }

  Future<void> sendToWhatsApp() async {
    if (checkedCount.value == 0) {
      AppSnackbar.info('Centang minimal satu barang.');
      return;
    }
    try {
      await _share.shareToWhatsApp(buildMessage());
    } catch (error) {
      AppSnackbar.error(AppException.from(error).message);
    }
  }

  void openProduct(Product p) => Get.toNamed<void>(Routes.productDetail, arguments: p.id);

  @override
  void onClose() {
    for (final i in _items) {
      i.dispose();
    }
    super.onClose();
  }
}
