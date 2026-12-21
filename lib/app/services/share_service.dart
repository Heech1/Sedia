import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/errors/app_exception.dart';

/// Ekspor CSV dan berbagi teks (mis. daftar kulakan ke WhatsApp).
class ShareService {
  static final Csv _csv = Csv();

  /// Isi file CSV (UTF-8 tanpa BOM). BOM sengaja tidak dipakai: Google
  /// Sheets di HP menampilkannya sebagai "ï»¿" di judul kolom pertama.
  static String csvText(List<List<Object?>> rows) => _csv.encode(rows);

  /// Tulis [rows] ke file CSV sementara lalu buka lembar berbagi.
  Future<void> shareCsv({
    required String fileName,
    required List<List<Object?>> rows,
    String? message,
  }) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(csvText(rows));
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          text: message,
        ),
      );
    } catch (_) {
      throw const AppException('Gagal membuat file CSV. Coba lagi.');
    }
  }

  /// Kirim teks ke WhatsApp; jika WhatsApp tidak ada, pakai lembar berbagi.
  Future<void> shareToWhatsApp(String text) async {
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((Object _) => false);
    if (!opened) await shareText(text);
  }

  Future<void> shareText(String text) => SharePlus.instance.share(ShareParams(text: text));
}
