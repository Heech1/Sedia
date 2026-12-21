import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

/// Kesalahan yang pesannya sudah ramah untuk ditampilkan ke pengguna.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  /// Ubah error apa pun menjadi [AppException] berbahasa Indonesia.
  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) return AppException(_authMessage(error.code));
    if (error is FirebaseException) return AppException(_firebaseMessage(error.code));
    if (error is SocketException || error is TimeoutException) {
      return const AppException('Koneksi internet bermasalah. Coba lagi sebentar lagi.');
    }
    return const AppException('Terjadi kesalahan. Coba lagi.');
  }

  static String _authMessage(String code) => switch (code) {
    'invalid-email' => 'Format email belum benar.',
    'user-disabled' => 'Akun ini dinonaktifkan.',
    'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email atau kata sandi salah.',
    'email-already-in-use' => 'Email sudah terdaftar. Masuk dengan email ini.',
    'weak-password' => 'Kata sandi terlalu lemah. Gunakan minimal 8 karakter.',
    'too-many-requests' => 'Terlalu banyak percobaan. Tunggu beberapa menit.',
    'network-request-failed' => 'Tidak ada koneksi internet. Periksa jaringanmu.',
    'operation-not-allowed' => 'Metode masuk ini belum diaktifkan.',
    _ => 'Gagal memproses akun. Coba lagi.',
  };

  static String _firebaseMessage(String code) => switch (code) {
    'permission-denied' => 'Akses data ditolak. Coba masuk ulang.',
    'unavailable' => 'Server sedang tidak bisa dihubungi. Data aman di HP.',
    'deadline-exceeded' => 'Koneksi terlalu lambat. Coba lagi.',
    _ => 'Gagal terhubung ke server. Coba lagi.',
  };

  @override
  String toString() => message;
}
