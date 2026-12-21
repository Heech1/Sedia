import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../routes/app_routes.dart';

/// `lookup`: cari barang dari barcode (dari tab Scan).
/// `pickBarcode`: kembalikan kode ke halaman pemanggil (dari form barang).
enum ScannerMode { lookup, pickBarcode }

class ScannerController extends GetxController {
  ScannerController(this._products);

  final ProductRepository _products;

  late final ScannerMode mode;
  final MobileScannerController camera = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.qrCode,
    ],
  );

  final RxBool torchOn = false.obs;

  /// Barang yang ditemukan dari hasil scan (mode lookup).
  final Rxn<Product> found = Rxn<Product>();

  /// Barcode yang belum terdaftar (mode lookup).
  final RxnString unknownCode = RxnString();

  bool _busy = false;

  String get hint => mode == ScannerMode.pickBarcode
      ? 'Arahkan kamera ke barcode kemasan'
      : 'Arahkan kamera ke barcode barang';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    mode = args is ScannerMode ? args : ScannerMode.lookup;
  }

  Future<void> onDetect(BarcodeCapture capture) async {
    final code = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (code == null || code.isEmpty) return;
    await handleCode(code);
  }

  Future<void> handleCode(String code) async {
    if (_busy) return;
    _busy = true;
    await HapticFeedback.mediumImpact();

    if (mode == ScannerMode.pickBarcode) {
      Get.back(result: code);
      return;
    }

    try {
      await camera.stop();
      final product = await _products.getByBarcode(code);
      found.value = product;
      unknownCode.value = product == null ? code : null;
    } on AppException {
      unknownCode.value = code;
    }
  }

  Future<void> resume() async {
    found.value = null;
    unknownCode.value = null;
    _busy = false;
    await camera.start();
  }

  Future<void> toggleTorch() async {
    await camera.toggleTorch();
    torchOn.toggle();
  }

  // ---------- Aksi setelah barang ditemukan ----------

  Future<void> recordMovement(MovementType type) async {
    final product = found.value;
    if (product == null) return;
    await Get.offNamed<void>(Routes.movementForm, arguments: {'productId': product.id, 'type': type});
  }

  Future<void> openDetail() async {
    final product = found.value;
    if (product != null) await Get.offNamed<void>(Routes.productDetail, arguments: product.id);
  }

  Future<void> addNewProduct() async {
    final code = unknownCode.value;
    await Get.offNamed<void>(Routes.productForm, arguments: {'barcode': code});
  }

  /// Input manual saat barcode rusak/tidak terbaca.
  Future<void> submitManual(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await handleCode(trimmed);
  }

  @override
  void onClose() {
    camera.dispose();
    super.onClose();
  }
}
