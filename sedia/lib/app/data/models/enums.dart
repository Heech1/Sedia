/// Jenis mutasi stok.
enum MovementType {
  initial('initial', 'Stok awal'),
  stockIn('in', 'Masuk'),
  stockOut('out', 'Keluar'),
  adjust('adjust', 'Koreksi');

  const MovementType(this.value, this.label);

  /// Nilai yang disimpan di database.
  final String value;
  final String label;

  static MovementType fromValue(String value) =>
      values.firstWhere((t) => t.value == value, orElse: () => stockIn);
}

/// Alasan mutasi stok.
enum MovementReason {
  initial('initial', 'Stok awal'),
  restock('restock', 'Kulakan'),
  customerReturn('customer_return', 'Retur pelanggan'),
  sold('sold', 'Terjual'),
  damaged('damaged', 'Rusak'),
  expired('expired', 'Kedaluwarsa'),
  ownUse('own_use', 'Dipakai sendiri'),
  correction('correction', 'Hitung ulang stok'),
  other('other', 'Lainnya');

  const MovementReason(this.value, this.label);

  final String value;
  final String label;

  static MovementReason fromValue(String value) =>
      values.firstWhere((r) => r.value == value, orElse: () => other);

  /// Alasan yang relevan untuk tiap jenis mutasi (ditampilkan sebagai chip).
  static List<MovementReason> forType(MovementType type) => switch (type) {
    MovementType.stockIn => const [restock, customerReturn, other],
    MovementType.stockOut => const [sold, damaged, expired, ownUse, other],
    MovementType.adjust => const [correction, damaged, other],
    MovementType.initial => const [initial],
  };
}

/// Status stok sebuah barang terhadap stok minimum.
enum StockStatus {
  safe('Aman'),
  low('Menipis'),
  empty('Habis');

  const StockStatus(this.label);
  final String label;
}

/// Status sinkronisasi baris lokal dengan Firestore.
enum SyncStatus {
  synced('synced'),
  pending('pending');

  const SyncStatus(this.value);
  final String value;

  static SyncStatus fromValue(String? value) => value == synced.value ? synced : pending;
}

/// Urutan daftar barang.
enum ProductSort {
  nameAsc('Nama A–Z'),
  stockAsc('Stok paling sedikit'),
  recentlyUpdated('Terakhir diubah');

  const ProductSort(this.label);
  final String label;
}
