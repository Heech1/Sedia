import 'dart:async';

import 'package:get/get.dart';

import '../core/utils/debouncer.dart';
import '../data/datasources/local/app_database.dart';
import '../data/datasources/local/product_local_source.dart';
import '../data/models/product.dart';
import 'notification_service.dart';
import 'preferences_service.dart';

/// Mengawasi stok dan memicu peringatan.
///
/// Setiap kali tabel barang berubah (dari mutasi di HP ini maupun hasil
/// sinkron), layanan ini:
/// 1. menghitung jumlah barang yang perlu dikulak ([restockCount]),
/// 2. mengirim notifikasi untuk barang yang baru menipis/habis (sekali saja),
/// 3. memperbarui isi pengingat harian.
class StockAlertService extends GetxService {
  StockAlertService(this._database, this._products, this._notifications, this._prefs);

  final AppDatabase _database;
  final ProductLocalSource _products;
  final NotificationService _notifications;
  final PreferencesService _prefs;
  final Debouncer _debouncer = Debouncer(const Duration(milliseconds: 400));

  /// Jumlah barang menipis/habis — dipakai titik merah di ikon lonceng.
  final RxInt restockCount = 0.obs;

  /// Barang menipis/habis hasil pengecekan terakhir (untuk isi pengingat).
  List<Product> _needRestock = const [];

  StreamSubscription<String>? _subscription;

  Future<void> start() async {
    await _subscription?.cancel();
    _subscription = _database.changesOf({Tables.products}).listen((_) => _debouncer.run(evaluate));
    await evaluate();
  }

  Future<void> stop() async {
    _debouncer.dispose();
    await _subscription?.cancel();
    _subscription = null;
    restockCount.value = 0;
    _needRestock = const [];
  }

  Future<void> evaluate() async {
    if (!_database.isOpen) return;
    await _products.resetRecoveredAlerts();
    final needing = await _products.getNeedingRestock();
    _needRestock = needing;
    restockCount.value = needing.length;

    if (_prefs.lowStockAlertEnabled) {
      for (final product in needing.where((p) => !p.lowStockNotified)) {
        await _notifications.showLowStock(product);
        await _products.setLowStockNotified(product.id, value: true);
      }
    }
    await rescheduleDailyReminder();
  }

  Future<void> rescheduleDailyReminder() async {
    if (_prefs.dailyReminderEnabled) {
      await _notifications.scheduleDailyReminder(time: _prefs.dailyReminderTime, needRestock: _needRestock);
    } else {
      await _notifications.cancelDailyReminder();
    }
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
