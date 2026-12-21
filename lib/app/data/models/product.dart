import 'enums.dart';

/// Barang dagangan toko.
///
/// Immutable: setiap perubahan membuat objek baru lewat [copyWith].
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.unit,
    required this.buyPrice,
    required this.sellPrice,
    required this.stock,
    required this.minStock,
    required this.createdAt,
    required this.updatedAt,
    this.barcode,
    this.note,
    this.imageBase64,
    this.lowStockNotified = false,
    this.isDeleted = false,
    this.syncStatus = SyncStatus.pending,
  });

  final String id;
  final String name;
  final String? barcode;
  final String categoryId;
  final String unit;
  final int buyPrice;
  final int sellPrice;
  final double stock;
  final double minStock;
  final String? note;
  final String? imageBase64;
  final bool lowStockNotified;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  // ---------- Turunan (logika baca) ----------

  StockStatus get status {
    if (stock <= 0) return StockStatus.empty;
    if (stock <= minStock) return StockStatus.low;
    return StockStatus.safe;
  }

  bool get needsRestock => status != StockStatus.safe;

  /// Nilai modal yang tertahan di stok.
  double get stockValue => stock * buyPrice;

  int get margin => sellPrice - buyPrice;

  /// Persentase margin terhadap harga beli (0 bila harga beli 0).
  double get marginPercent => buyPrice == 0 ? 0 : margin / buyPrice * 100;

  /// Posisi stok untuk gauge: 1.0 = dua kali stok minimum atau lebih.
  double get stockLevel {
    final full = minStock <= 0 ? (stock <= 0 ? 1 : stock) : minStock * 2;
    return (stock / full).clamp(0, 1).toDouble();
  }

  /// Saran jumlah kulakan agar stok kembali ke 2× stok minimum.
  double get suggestedRestock {
    final target = minStock <= 0 ? 1 : minStock * 2;
    final need = target - stock;
    return need <= 0 ? 0 : need.ceilToDouble();
  }

  // ---------- Salinan ----------

  Product copyWith({
    String? name,
    String? barcode,
    bool clearBarcode = false,
    String? categoryId,
    String? unit,
    int? buyPrice,
    int? sellPrice,
    double? stock,
    double? minStock,
    String? note,
    String? imageBase64,
    bool clearImage = false,
    bool? lowStockNotified,
    bool? isDeleted,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      barcode: clearBarcode ? null : (barcode ?? this.barcode),
      categoryId: categoryId ?? this.categoryId,
      unit: unit ?? this.unit,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      note: note ?? this.note,
      imageBase64: clearImage ? null : (imageBase64 ?? this.imageBase64),
      lowStockNotified: lowStockNotified ?? this.lowStockNotified,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  // ---------- SQLite ----------

  Map<String, Object?> toDb() => {
    'id': id,
    'name': name,
    'barcode': barcode,
    'category_id': categoryId,
    'unit': unit,
    'buy_price': buyPrice,
    'sell_price': sellPrice,
    'stock': stock,
    'min_stock': minStock,
    'note': note,
    'image_base64': imageBase64,
    'low_stock_notified': lowStockNotified ? 1 : 0,
    'is_deleted': isDeleted ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'sync_status': syncStatus.value,
  };

  factory Product.fromDb(Map<String, Object?> row) => Product(
    id: row['id']! as String,
    name: row['name']! as String,
    barcode: row['barcode'] as String?,
    categoryId: row['category_id']! as String,
    unit: row['unit']! as String,
    buyPrice: (row['buy_price']! as num).toInt(),
    sellPrice: (row['sell_price']! as num).toInt(),
    stock: (row['stock']! as num).toDouble(),
    minStock: (row['min_stock']! as num).toDouble(),
    note: row['note'] as String?,
    imageBase64: row['image_base64'] as String?,
    lowStockNotified: row['low_stock_notified'] == 1,
    isDeleted: row['is_deleted'] == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
    syncStatus: SyncStatus.fromValue(row['sync_status'] as String?),
  );

  // ---------- Firestore ----------

  Map<String, Object?> toFirestore() => {
    'name': name,
    'barcode': barcode,
    'categoryId': categoryId,
    'unit': unit,
    'buyPrice': buyPrice,
    'sellPrice': sellPrice,
    'stock': stock,
    'minStock': minStock,
    'note': note,
    'imageBase64': imageBase64,
    'isDeleted': isDeleted,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
  };

  factory Product.fromFirestore(String id, Map<String, dynamic> data) => Product(
    id: id,
    name: data['name'] as String? ?? '',
    barcode: data['barcode'] as String?,
    categoryId: data['categoryId'] as String? ?? '',
    unit: data['unit'] as String? ?? 'pcs',
    buyPrice: (data['buyPrice'] as num? ?? 0).toInt(),
    sellPrice: (data['sellPrice'] as num? ?? 0).toInt(),
    stock: (data['stock'] as num? ?? 0).toDouble(),
    minStock: (data['minStock'] as num? ?? 0).toDouble(),
    note: data['note'] as String?,
    imageBase64: data['imageBase64'] as String?,
    isDeleted: data['isDeleted'] as bool? ?? false,
    createdAt: DateTime.fromMillisecondsSinceEpoch((data['createdAt'] as num? ?? 0).toInt()),
    updatedAt: DateTime.fromMillisecondsSinceEpoch((data['updatedAt'] as num? ?? 0).toInt()),
    syncStatus: SyncStatus.synced,
  );
}
