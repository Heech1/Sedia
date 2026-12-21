import 'enums.dart';

/// Satu catatan mutasi stok (barang masuk, keluar, atau penyesuaian).
///
/// Mutasi bersifat append-only: isinya tidak pernah diubah, sehingga
/// riwayat stok selalu bisa ditelusuri. Satu-satunya pengecualian adalah
/// [isDeleted], dipakai saat barang yang salah input dihapus beserta
/// riwayatnya (hapus lunak agar ikut tersinkron ke perangkat lain).
class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.type,
    required this.reason,
    required this.quantity,
    required this.stockBefore,
    required this.stockAfter,
    required this.createdAt,
    required this.updatedAt,
    this.note,
    this.buyPrice,
    this.sellPrice,
    this.isDeleted = false,
    this.syncStatus = SyncStatus.pending,
  });

  final String id;
  final String productId;

  /// Disalin dari barang agar riwayat tetap terbaca walau barang dihapus.
  final String productName;
  final String unit;
  final MovementType type;
  final MovementReason reason;

  /// Selalu positif; arah perubahan dilihat dari [delta].
  final double quantity;
  final double stockBefore;
  final double stockAfter;
  final String? note;

  /// Harga beli & jual barang saat mutasi dicatat, agar laporan untung tidak
  /// berubah ketika harga barang diubah belakangan. `null` untuk catatan
  /// lama (sebelum harga ikut disimpan).
  final int? buyPrice;
  final int? sellPrice;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final SyncStatus syncStatus;

  /// Perubahan stok bertanda (+ masuk, − keluar).
  double get delta => stockAfter - stockBefore;

  bool get isIncrease => delta >= 0;

  StockMovement copyWith({SyncStatus? syncStatus}) => StockMovement(
    id: id,
    productId: productId,
    productName: productName,
    unit: unit,
    type: type,
    reason: reason,
    quantity: quantity,
    stockBefore: stockBefore,
    stockAfter: stockAfter,
    note: note,
    buyPrice: buyPrice,
    sellPrice: sellPrice,
    createdAt: createdAt,
    updatedAt: updatedAt,
    isDeleted: isDeleted,
    syncStatus: syncStatus ?? this.syncStatus,
  );

  Map<String, Object?> toDb() => {
    'id': id,
    'product_id': productId,
    'product_name': productName,
    'unit': unit,
    'type': type.value,
    'reason': reason.value,
    'quantity': quantity,
    'stock_before': stockBefore,
    'stock_after': stockAfter,
    'note': note,
    'buy_price': buyPrice,
    'sell_price': sellPrice,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'is_deleted': isDeleted ? 1 : 0,
    'sync_status': syncStatus.value,
  };

  factory StockMovement.fromDb(Map<String, Object?> row) => StockMovement(
    id: row['id']! as String,
    productId: row['product_id']! as String,
    productName: row['product_name']! as String,
    unit: row['unit'] as String? ?? 'pcs',
    type: MovementType.fromValue(row['type']! as String),
    reason: MovementReason.fromValue(row['reason']! as String),
    quantity: (row['quantity']! as num).toDouble(),
    stockBefore: (row['stock_before']! as num).toDouble(),
    stockAfter: (row['stock_after']! as num).toDouble(),
    note: row['note'] as String?,
    buyPrice: (row['buy_price'] as num?)?.toInt(),
    sellPrice: (row['sell_price'] as num?)?.toInt(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
    isDeleted: row['is_deleted'] == 1,
    syncStatus: SyncStatus.fromValue(row['sync_status'] as String?),
  );

  Map<String, Object?> toFirestore() => {
    'productId': productId,
    'productName': productName,
    'unit': unit,
    'type': type.value,
    'reason': reason.value,
    'quantity': quantity,
    'stockBefore': stockBefore,
    'stockAfter': stockAfter,
    'note': note,
    'buyPrice': buyPrice,
    'sellPrice': sellPrice,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
    'isDeleted': isDeleted,
  };

  factory StockMovement.fromFirestore(String id, Map<String, dynamic> data) => StockMovement(
    id: id,
    productId: data['productId'] as String? ?? '',
    productName: data['productName'] as String? ?? '',
    unit: data['unit'] as String? ?? 'pcs',
    type: MovementType.fromValue(data['type'] as String? ?? 'in'),
    reason: MovementReason.fromValue(data['reason'] as String? ?? 'other'),
    quantity: (data['quantity'] as num? ?? 0).toDouble(),
    stockBefore: (data['stockBefore'] as num? ?? 0).toDouble(),
    stockAfter: (data['stockAfter'] as num? ?? 0).toDouble(),
    note: data['note'] as String?,
    buyPrice: (data['buyPrice'] as num?)?.toInt(),
    sellPrice: (data['sellPrice'] as num?)?.toInt(),
    createdAt: DateTime.fromMillisecondsSinceEpoch((data['createdAt'] as num? ?? 0).toInt()),
    updatedAt: DateTime.fromMillisecondsSinceEpoch((data['updatedAt'] as num? ?? 0).toInt()),
    isDeleted: data['isDeleted'] as bool? ?? false,
    syncStatus: SyncStatus.synced,
  );
}
