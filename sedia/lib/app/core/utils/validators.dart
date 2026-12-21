import 'formatters.dart';

/// Kumpulan validator form. Mengembalikan pesan error, atau `null` bila valid.
///
/// Dipakai langsung di `TextFormField(validator: ...)`.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final RegExp _barcode = RegExp(r'^[A-Za-z0-9-]{4,32}$');

  static String? required(String? value, {String field = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) return '$field wajib diisi';
    return null;
  }

  static String? email(String? value) {
    final req = required(value, field: 'Email');
    if (req != null) return req;
    if (!_email.hasMatch(value!.trim())) return 'Format email belum benar';
    return null;
  }

  static String? password(String? value) {
    final req = required(value, field: 'Kata sandi');
    if (req != null) return req;
    if (value!.length < 8) return 'Kata sandi minimal 8 karakter';
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      final req = required(value, field: 'Konfirmasi kata sandi');
      if (req != null) return req;
      if (value != original()) return 'Kata sandi tidak sama';
      return null;
    };
  }

  static String? name(String? value, {String field = 'Nama', int min = 2, int max = 60}) {
    final req = required(value, field: field);
    if (req != null) return req;
    final length = value!.trim().length;
    if (length < min) return '$field minimal $min karakter';
    if (length > max) return '$field maksimal $max karakter';
    return null;
  }

  /// Barcode boleh kosong; jika diisi harus 4–32 huruf/angka.
  static String? barcode(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!_barcode.hasMatch(value.trim())) {
      return 'Barcode 4–32 karakter huruf/angka';
    }
    return null;
  }

  /// Angka wajib ≥ 0 (harga, stok, stok minimum).
  static String? nonNegative(String? value, {String field = 'Nilai'}) {
    final req = required(value, field: field);
    if (req != null) return req;
    final number = Formatters.parseNumber(value);
    if (number == null) return '$field harus berupa angka';
    if (number < 0) return '$field tidak boleh negatif';
    return null;
  }

  /// Angka wajib > 0 (jumlah mutasi).
  static String? positive(String? value, {String field = 'Jumlah'}) {
    final base = nonNegative(value, field: field);
    if (base != null) return base;
    if (Formatters.parseNumber(value)! <= 0) return '$field harus lebih dari 0';
    return null;
  }
}
