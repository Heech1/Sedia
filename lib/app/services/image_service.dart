import 'dart:convert';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

import '../core/errors/app_exception.dart';

/// Ambil foto barang dari kamera/galeri lalu perkecil menjadi thumbnail.
///
/// Foto disimpan sebagai teks base64 (≤ ±60 KB) di data barang, karena
/// Firebase Storage pada proyek baru memerlukan paket berbayar.
class ImageService {
  final ImagePicker _picker = ImagePicker();

  static const int _maxSize = 480;
  static const int _quality = 70;

  /// Mengembalikan base64 gambar, atau `null` jika pengguna membatalkan.
  Future<String?> pick({required bool fromCamera}) async {
    try {
      final file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (file == null) return null;
      final bytes = await FlutterImageCompress.compressWithFile(
        file.path,
        minWidth: _maxSize,
        minHeight: _maxSize,
        quality: _quality,
      );
      if (bytes == null) throw const AppException('Foto tidak bisa diproses.');
      return base64Encode(bytes);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException('Gagal mengambil foto. Periksa izin kamera/galeri.');
    }
  }
}
