import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/movement_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../services/stock_calculator.dart';
import '../../../widgets/app_feedback.dart';
import '../../scanner/scanner_launcher.dart';

/// Form catat barang masuk / keluar / penyesuaian stok.
///
/// Argumen route (opsional): `{'productId': String, 'type': MovementType}`.
class MovementFormController extends GetxController {
  MovementFormController(this._movements, this._products);

  final MovementRepository _movements;
  final ProductRepository _products;

  static const List<MovementType> types = [MovementType.stockIn, MovementType.stockOut, MovementType.adjust];

  final quantityController = TextEditingController(text: '1');
  final noteController = TextEditingController();

  final Rx<MovementType> type = MovementType.stockIn.obs;
  final Rx<MovementReason> reason = MovementReason.restock.obs;
  final Rxn<Product> product = Rxn<Product>();
  final RxDouble quantity = 1.0.obs;
  final RxBool isSaving = false.obs;

  /// Pesan bila produk belum dipilih saat menyimpan.
  final RxnString productError = RxnString();

  List<MovementReason> get reasons => MovementReason.forType(type.value);

  bool get isAdjust => type.value == MovementType.adjust;

  String get quantityLabel => isAdjust ? 'Stok fisik hasil hitung' : 'Jumlah';

  /// Hasil perhitungan stok untuk pratinjau; `null` + [previewError] bila
  /// input belum valid.
  StockCalculation? get preview {
    final p = product.value;
    if (p == null) return null;
    try {
      return StockCalculator.apply(current: p.stock, type: type.value, input: quantity.value, unit: p.unit);
    } on AppException {
      return null;
    }
  }

  String? get previewError {
    final p = product.value;
    if (p == null) return null;
    try {
      StockCalculator.apply(current: p.stock, type: type.value, input: quantity.value, unit: p.unit);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      if (args['type'] is MovementType) setType(args['type'] as MovementType);
      if (args['productId'] is String) _loadProduct(args['productId'] as String);
    }
  }

  Future<void> _loadProduct(String id) async {
    final p = await _products.getById(id);
    if (p != null) selectProduct(p);
  }

  void setType(MovementType value) {
    type.value = value;
    reason.value = MovementReason.forType(value).first;
    if (value == MovementType.adjust && product.value != null) {
      _setQuantity(product.value!.stock);
    } else if (quantity.value <= 0) {
      _setQuantity(1);
    }
  }

  void setReason(MovementReason value) => reason.value = value;

  void selectProduct(Product value) {
    product.value = value;
    productError.value = null;
    if (isAdjust) _setQuantity(value.stock);
  }

  void onQuantityChanged(double value) => quantity.value = value;

  void _setQuantity(double value) {
    quantity.value = value;
    quantityController.text = Formatters.quantity(value);
  }

  Future<List<Product>> searchProducts(String query) => _products.getAll(query: query);

  Future<Product?> findByBarcode(String code) => _products.getByBarcode(code);

  /// Scan barcode lalu langsung pilih barangnya — cocok saat cek gudang,
  /// tidak perlu mengetik nama atau nomor barcode.
  Future<void> scanProduct() async {
    final code = await pickBarcode();
    if (code == null || code.isEmpty) return;
    try {
      final found = await findByBarcode(code);
      if (found == null) {
        AppSnackbar.error('Barcode $code belum terdaftar. Tambahkan dulu di menu Barang.');
        return;
      }
      selectProduct(found);
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    }
  }

  Future<void> save() async {
    if (isSaving.value) return;
    final p = product.value;
    if (p == null) {
      productError.value = 'Pilih barang terlebih dahulu';
      return;
    }
    final error = previewError;
    if (error != null) {
      AppSnackbar.error(error);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    isSaving.value = true;
    try {
      final result = await _movements.record(
        productId: p.id,
        type: type.value,
        reason: reason.value,
        input: quantity.value,
        note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
      );
      Get.back<void>();
      final after = result.product;
      AppSnackbar.success(
        '${type.value.label} tercatat. Stok ${after.name} kini ${Formatters.quantity(after.stock)} ${after.unit}.',
      );
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    quantityController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
