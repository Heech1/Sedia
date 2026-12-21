import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Nama tabel SQLite.
abstract final class Tables {
  static const String categories = 'categories';
  static const String products = 'products';
  static const String movements = 'movements';
}

/// Pembungkus database SQLite lokal.
///
/// - Satu file database per akun (`sedia_<uid>.db`) agar data antar akun
///   tidak tercampur.
/// - [changes] memberi tahu layar mana pun ketika isi tabel berubah,
///   sehingga Beranda, Daftar Barang, dan Detail ikut ter-update otomatis.
class AppDatabase {
  /// v2: kolom `is_deleted` di tabel mutasi.
  /// v3: harga beli & jual saat mutasi dicatat (`buy_price`, `sell_price`).
  static const int _version = 3;

  Database? _db;
  String? _uid;
  final StreamController<String> _changes = StreamController<String>.broadcast();

  bool get isOpen => _db != null;
  String? get uid => _uid;

  Database get db {
    final database = _db;
    if (database == null) {
      throw StateError('Database belum dibuka. Panggil open(uid) setelah login.');
    }
    return database;
  }

  /// Aliran nama tabel yang baru berubah.
  Stream<String> get changes => _changes.stream;

  /// Aliran perubahan hanya untuk tabel tertentu.
  Stream<String> changesOf(Set<String> tables) => _changes.stream.where(tables.contains);

  /// Beri tahu pendengar bahwa tabel berubah.
  void notify(Iterable<String> tables) {
    for (final table in tables.toSet()) {
      _changes.add(table);
    }
  }

  Future<void> open(String uid) async {
    if (_db != null && _uid == uid) return;
    await close();
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'sedia_$uid.db'),
      version: _version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = OFF'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    _uid = uid;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
    _uid = null;
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch()
      ..execute('''
        CREATE TABLE ${Tables.categories} (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          icon_key TEXT NOT NULL,
          color_index INTEGER NOT NULL DEFAULT 0,
          is_deleted INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          sync_status TEXT NOT NULL DEFAULT 'pending'
        )''')
      ..execute('''
        CREATE TABLE ${Tables.products} (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          barcode TEXT,
          category_id TEXT NOT NULL,
          unit TEXT NOT NULL,
          buy_price INTEGER NOT NULL DEFAULT 0,
          sell_price INTEGER NOT NULL DEFAULT 0,
          stock REAL NOT NULL DEFAULT 0,
          min_stock REAL NOT NULL DEFAULT 0,
          note TEXT,
          image_base64 TEXT,
          low_stock_notified INTEGER NOT NULL DEFAULT 0,
          is_deleted INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          sync_status TEXT NOT NULL DEFAULT 'pending'
        )''')
      ..execute('''
        CREATE TABLE ${Tables.movements} (
          id TEXT PRIMARY KEY,
          product_id TEXT NOT NULL,
          product_name TEXT NOT NULL,
          unit TEXT NOT NULL DEFAULT 'pcs',
          type TEXT NOT NULL,
          reason TEXT NOT NULL,
          quantity REAL NOT NULL,
          stock_before REAL NOT NULL,
          stock_after REAL NOT NULL,
          note TEXT,
          buy_price INTEGER,
          sell_price INTEGER,
          is_deleted INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          sync_status TEXT NOT NULL DEFAULT 'pending'
        )''')
      ..execute('CREATE INDEX idx_products_barcode ON ${Tables.products}(barcode)')
      ..execute('CREATE INDEX idx_products_category ON ${Tables.products}(category_id)')
      ..execute('CREATE INDEX idx_movements_product ON ${Tables.movements}(product_id)')
      ..execute('CREATE INDEX idx_movements_created ON ${Tables.movements}(created_at)');
    await batch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE ${Tables.movements} ADD COLUMN is_deleted INTEGER NOT NULL DEFAULT 0');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE ${Tables.movements} ADD COLUMN buy_price INTEGER');
      await db.execute('ALTER TABLE ${Tables.movements} ADD COLUMN sell_price INTEGER');
    }
  }
}
