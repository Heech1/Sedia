/// Konstanta umum aplikasi.
abstract final class AppConstants {
  static const String appName = 'Sedia';
  static const String tagline = 'Selalu sedia, tak pernah kehabisan.';
  static const String appVersion = '1.0.0';

  /// Satuan barang yang umum di toko sembako.
  static const List<String> units = [
    'pcs',
    'kg',
    'liter',
    'karung',
    'dus',
    'pak',
    'renteng',
    'tabung',
    'botol',
    'sachet',
  ];

  /// Kategori bawaan untuk akun baru: (nama, kunci ikon).
  static const List<(String, String)> defaultCategories = [
    ('Beras & Biji-bijian', 'wheat'),
    ('Minyak & Mentega', 'droplet'),
    ('Gula & Pemanis', 'candy'),
    ('Bumbu Dapur', 'soup'),
    ('Mi & Makanan Instan', 'cookie'),
    ('Minuman', 'cupSoda'),
    ('Telur & Susu', 'egg'),
    ('Rokok', 'cigarette'),
    ('Gas & Rumah Tangga', 'flame'),
    ('Lainnya', 'package'),
  ];

  /// Jeda pencarian agar query tidak dijalankan setiap ketukan.
  static const Duration searchDebounce = Duration(milliseconds: 300);

  /// Batas waktu operasi jaringan sebelum dianggap gagal.
  /// OAuth client ID tipe "web" dari google-services.json. Dipakai login
  /// Google untuk meminta ID token yang bisa diverifikasi Firebase Auth.
  /// Bukan rahasia: nilai ini memang ikut di dalam APK.
  static const String googleServerClientId =
      '29029729733-67uhl5e6c1es5fkeeu6aufv6q5b0sn78.apps.googleusercontent.com';

  static const Duration networkTimeout = Duration(seconds: 15);

  /// Jumlah hari yang tersedia untuk laporan.
  static const List<int> reportPeriods = [7, 30];
}
