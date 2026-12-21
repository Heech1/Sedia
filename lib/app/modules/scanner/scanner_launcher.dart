import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import 'controllers/scanner_controller.dart';

/// Membuka kamera untuk mengambil satu kode barcode, lalu kembali ke halaman
/// pemanggil dengan kodenya (null kalau dibatalkan).
///
/// Dipakai di form barang, Catat stok, pencarian Barang, dan pencarian Riwayat.
Future<String?> pickBarcode() async {
  // Sengaja tanpa `toNamed<String>`: GetX selalu membuat `GetPageRoute<dynamic>`,
  // sehingga versi bertipe gagal di-cast dan halaman scan tidak pernah terbuka.
  final result = await Get.toNamed<dynamic>(Routes.scanner, arguments: ScannerMode.pickBarcode);
  return result is String ? result : null;
}
