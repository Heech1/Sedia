import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/product.dart';
import '../../../data/models/product_category.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/image_service.dart';
import '../../../widgets/app_feedback.dart';
import '../../scanner/scanner_launcher.dart';
import '../../shared/category_lookup_mixin.dart';
import '../widgets/unit_picker.dart';

/// Form tambah/ubah barang.
///
/// Argumen route: `Product` (mode ubah) atau `{'barcode': String}`
/// (tambah dari hasil scan barcode yang belum terdaftar).
class ProductFormController extends GetxController with CategoryLookupMixin {
  ProductFormController(this._products, this._images);

  final ProductRepository _products;
  final ImageService _images;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final barcodeController = TextEditingController();
  final buyPriceController = TextEditingController();
  final sellPriceController = TextEditingController();
  final minStockController = TextEditingController(text: '5');
  final initialStockController = TextEditingController(text: '0');
  final noteController = TextEditingController();

  final RxnString categoryId = RxnString();
  final RxString unit = AppConstants.units.first.obs;

  /// Satuan bawaan + satuan buatan pengguna (dari barang yang sudah ada).
  final RxList<String> unitOptions = <String>[...AppConstants.units].obs;
  final RxnString imageBase64 = RxnString();
  final RxBool isSaving = false.obs;

  /// Pesan error kategori (dropdown kustom tidak ikut `Form.validate`).
  final RxnString categoryError = RxnString();

  Product? _editing;

  bool get isEditing => _editing != null;
  String get title => isEditing ? 'Ubah barang' : 'Barang baru';

  /// Dicari dari [categories] (RxList) agar tampilan ikut diperbarui saat
  /// daftar kategori selesai dimuat.
  ProductCategory? get selectedCategory {
    final id = categoryId.value;
    return id == null ? null : categories.firstWhereOrNull((c) => c.id == id);
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Product) {
      _fill(args);
    } else if (args is Map && args['barcode'] is String) {
      barcodeController.text = args['barcode'] as String;
    }
    watchCategories();
    loadCategories();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    try {
      unitOptions.assignAll(await _products.unitOptions());
    } catch (_) {
      // Tetap memakai satuan bawaan.
    }
  }

  void _fill(Product p) {
    _editing = p;
    nameController.text = p.name;
    barcodeController.text = p.barcode ?? '';
    buyPriceController.text = Formatters.number(p.buyPrice);
    sellPriceController.text = Formatters.number(p.sellPrice);
    minStockController.text = Formatters.quantity(p.minStock);
    noteController.text = p.note ?? '';
    categoryId.value = p.categoryId;
    unit.value = p.unit;
    imageBase64.value = p.imageBase64;
  }

  // ---------- Interaksi field ----------

  void selectCategory(ProductCategory category) {
    categoryId.value = category.id;
    categoryError.value = null;
  }

  Future<void> pickUnit() async {
    final options = ProductRepository.mergeUnits(unitOptions, [unit.value]);
    final picked = await UnitPicker.show(options: options, selected: unit.value);
    if (picked != null) unit.value = picked;
  }

  Future<void> pickImage({required bool fromCamera}) async {
    try {
      final result = await _images.pick(fromCamera: fromCamera);
      if (result != null) imageBase64.value = result;
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    }
  }

  void removeImage() => imageBase64.value = null;

  Future<void> scanBarcode() async {
    final code = await pickBarcode();
    if (code != null && code.isNotEmpty) barcodeController.text = code;
  }

  /// Validasi silang: harga jual sebaiknya tidak di bawah harga beli.
  String? validateSellPrice(String? value) {
    final sell = Formatters.parseNumber(value);
    if (sell == null) return 'Harga jual wajib diisi';
    final buy = Formatters.parseNumber(buyPriceController.text) ?? 0;
    if (sell < buy) return 'Harga jual lebih rendah dari harga beli';
    return null;
  }

  // ---------- Simpan ----------

  Future<void> save() async {
    if (isSaving.value) return;
    final formValid = formKey.currentState?.validate() ?? false;
    final categoryValid = categoryId.value != null;
    categoryError.value = categoryValid ? null : 'Pilih kategori barang';
    if (!formValid || !categoryValid) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final input = ProductInput(
      name: nameController.text.trim(),
      barcode: barcodeController.text.trim().isEmpty ? null : barcodeController.text.trim(),
      categoryId: categoryId.value!,
      unit: unit.value,
      buyPrice: (Formatters.parseNumber(buyPriceController.text) ?? 0).round(),
      sellPrice: (Formatters.parseNumber(sellPriceController.text) ?? 0).round(),
      minStock: (Formatters.parseNumber(minStockController.text) ?? 0).toDouble(),
      note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
      imageBase64: imageBase64.value,
    );

    isSaving.value = true;
    try {
      if (_editing case final current?) {
        await _products.update(current, input);
        Get.back<void>();
        AppSnackbar.success('Perubahan ${input.name} disimpan');
      } else {
        final initial = (Formatters.parseNumber(initialStockController.text) ?? 0).toDouble();
        final created = await _products.create(input, initialStock: initial);
        await Get.offNamed<void>(Routes.productDetail, arguments: created.id);
        AppSnackbar.success('${input.name} ditambahkan');
      }
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    for (final c in [
      nameController,
      barcodeController,
      buyPriceController,
      sellPriceController,
      minStockController,
      initialStockController,
      noteController,
    ]) {
      c.dispose();
    }
    super.onClose();
  }
}
