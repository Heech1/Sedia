import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/debouncer.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/stock_movement.dart';
import '../../../data/repositories/movement_repository.dart';
import '../../../routes/app_routes.dart';
import '../../scanner/scanner_launcher.dart';
import '../../shared/auto_reload_mixin.dart';
import '../../shared/category_lookup_mixin.dart';

/// Rentang waktu filter riwayat.
enum HistoryRange {
  today('Hari ini', 1),
  week('7 hari', 7),
  month('30 hari', 30),
  all('Semua', null);

  const HistoryRange(this.label, this.days);
  final String label;
  final int? days;

  DateTime? get from {
    final d = days;
    if (d == null) return null;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).subtract(Duration(days: d - 1));
  }
}

/// Kombinasi filter Riwayat (jenis, periode, kategori).
@immutable
class HistoryFilter {
  const HistoryFilter({this.type, this.range = HistoryRange.week, this.categoryId});

  final MovementType? type;
  final HistoryRange range;
  final String? categoryId;

  /// Jumlah filter yang diubah dari bawaan (untuk badge di tombol filter).
  int get activeCount =>
      (type != null ? 1 : 0) + (range != HistoryRange.week ? 1 : 0) + (categoryId != null ? 1 : 0);

  HistoryFilter copyWith({
    MovementType? Function()? type,
    HistoryRange? range,
    String? Function()? categoryId,
  }) => HistoryFilter(
    type: type != null ? type() : this.type,
    range: range ?? this.range,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
  );

  @override
  bool operator ==(Object other) =>
      other is HistoryFilter && other.type == type && other.range == range && other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(type, range, categoryId);
}

/// Satu kelompok riwayat per hari.
class MovementDayGroup {
  const MovementDayGroup(this.day, this.items);
  final DateTime day;
  final List<StockMovement> items;
}

class MovementHistoryController extends GetxController
    with StateMixin<List<MovementDayGroup>>, CategoryLookupMixin, AutoReloadMixin {
  MovementHistoryController(this._movements);

  final MovementRepository _movements;

  static const int pageSize = 300;

  final Rx<HistoryFilter> filter = const HistoryFilter().obs;

  /// Pencarian per barang: nama (sebagian) atau barcode (persis).
  final TextEditingController searchController = TextEditingController();
  final RxString query = ''.obs;
  final Debouncer _searchDebouncer = Debouncer(AppConstants.searchDebounce);

  static const List<MovementType?> typeOptions = [
    null,
    MovementType.stockIn,
    MovementType.stockOut,
    MovementType.adjust,
  ];

  bool get isFiltered => query.value.isNotEmpty || filter.value.activeCount > 0;

  /// Ringkasan filter aktif, mis. "7 hari terakhir · Keluar · Minuman".
  String get filterSummary {
    final f = filter.value;
    return [
      switch (f.range) {
        HistoryRange.today => 'Hari ini',
        HistoryRange.all => 'Semua waktu',
        _ => '${f.range.label} terakhir',
      },
      f.type?.label ?? 'Semua jenis',
      if (f.categoryId != null) categoryOf(f.categoryId!)?.name ?? 'Kategori',
    ].join(' · ');
  }

  @override
  void onInit() {
    super.onInit();
    change(null, status: RxStatus.loading());
    reloadOn([_movements.changes], load);
    watchCategories(onChanged: filter.refresh);
    loadCategories();
    load();
  }

  Future<void> load() async {
    try {
      final f = filter.value;
      final items = await _movements.getHistory(
        type: f.type,
        categoryId: f.categoryId,
        search: query.value,
        from: f.range.from,
        limit: pageSize,
      );
      final groups = _groupByDay(items);
      change(groups, status: groups.isEmpty ? RxStatus.empty() : RxStatus.success());
    } catch (error) {
      change(null, status: RxStatus.error(AppException.from(error).message));
    }
  }

  List<MovementDayGroup> _groupByDay(List<StockMovement> items) {
    final groups = <MovementDayGroup>[];
    for (final m in items) {
      final day = DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day);
      if (groups.isNotEmpty && groups.last.day == day) {
        groups.last.items.add(m);
      } else {
        groups.add(MovementDayGroup(day, [m]));
      }
    }
    return groups;
  }

  void applyFilter(HistoryFilter value) {
    if (value == filter.value) return;
    filter.value = value;
    load();
  }

  void onSearchChanged(String text) {
    query.value = text.trim();
    _searchDebouncer.run(load);
  }

  /// Scan barcode lalu tampilkan riwayat barang tersebut.
  Future<void> scanToSearch() async {
    final code = await pickBarcode();
    if (code == null || code.isEmpty) return;
    searchController.text = code;
    query.value = code;
    await load();
  }

  /// Hapus pencarian dan kembalikan semua filter ke bawaan.
  void resetAll() {
    searchController.clear();
    query.value = '';
    filter.value = const HistoryFilter();
    load();
  }

  void openProduct(StockMovement m) => Get.toNamed<void>(Routes.productDetail, arguments: m.productId);

  void recordNew() => Get.toNamed<void>(Routes.movementForm);

  @override
  void onClose() {
    _searchDebouncer.dispose();
    searchController.dispose();
    super.onClose();
  }
}
