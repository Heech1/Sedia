import 'enums.dart';

/// Kategori barang (mis. "Beras & Biji-bijian").
///
/// Dinamai `ProductCategory` karena `Category` sudah dipakai Flutter.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorIndex,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.syncStatus = SyncStatus.pending,
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorIndex;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;

  ProductCategory copyWith({
    String? name,
    String? iconKey,
    int? colorIndex,
    bool? isDeleted,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
  }) {
    return ProductCategory(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorIndex: colorIndex ?? this.colorIndex,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, Object?> toDb() => {
    'id': id,
    'name': name,
    'icon_key': iconKey,
    'color_index': colorIndex,
    'is_deleted': isDeleted ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'sync_status': syncStatus.value,
  };

  factory ProductCategory.fromDb(Map<String, Object?> row) => ProductCategory(
    id: row['id']! as String,
    name: row['name']! as String,
    iconKey: row['icon_key']! as String,
    colorIndex: (row['color_index']! as num).toInt(),
    isDeleted: row['is_deleted'] == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
    syncStatus: SyncStatus.fromValue(row['sync_status'] as String?),
  );

  Map<String, Object?> toFirestore() => {
    'name': name,
    'iconKey': iconKey,
    'colorIndex': colorIndex,
    'isDeleted': isDeleted,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
  };

  factory ProductCategory.fromFirestore(String id, Map<String, dynamic> data) => ProductCategory(
    id: id,
    name: data['name'] as String? ?? '',
    iconKey: data['iconKey'] as String? ?? 'package',
    colorIndex: (data['colorIndex'] as num? ?? 0).toInt(),
    isDeleted: data['isDeleted'] as bool? ?? false,
    createdAt: DateTime.fromMillisecondsSinceEpoch((data['createdAt'] as num? ?? 0).toInt()),
    updatedAt: DateTime.fromMillisecondsSinceEpoch((data['updatedAt'] as num? ?? 0).toInt()),
    syncStatus: SyncStatus.synced,
  );
}
