import 'dart:async';

import 'package:get/get.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/debouncer.dart';
import '../data/datasources/local/app_database.dart';
import '../data/datasources/local/category_local_source.dart';
import '../data/datasources/local/movement_local_source.dart';
import '../data/datasources/local/product_local_source.dart';
import '../data/datasources/local/syncable_local_source.dart';
import '../data/datasources/remote/firestore_remote_source.dart';
import '../data/models/product.dart';
import '../data/models/product_category.dart';
import '../data/models/stock_movement.dart';
import 'connectivity_service.dart';
import 'preferences_service.dart';

/// Pasangan tabel lokal ↔ koleksi Firestore beserta cara konversinya.
class _SyncSpec<T> {
  const _SyncSpec({
    required this.collection,
    required this.local,
    required this.toRemote,
    required this.fromRemote,
  });

  final String collection;
  final SyncableLocalSource<T> local;
  final Map<String, Object?> Function(T item) toRemote;
  final T Function(String id, Map<String, dynamic> data) fromRemote;

  Future<int> push(FirestoreRemoteSource remote, String uid) async {
    final items = await local.pending();
    if (items.isEmpty) return 0;
    await remote.upsertMany(
      uid,
      collection,
      items.map((item) => (local.idOf(item), toRemote(item))).toList(),
    );
    await local.markSynced(items);
    return items.length;
  }

  /// Mengembalikan `updatedAt` terbesar yang diterima (untuk pull berikutnya).
  Future<int> pull(FirestoreRemoteSource remote, String uid, int since) async {
    final docs = await remote.fetchUpdatedSince(uid, collection, since);
    if (docs.isEmpty) return since;
    final items = docs.map((doc) => fromRemote(doc.$1, doc.$2)).toList();
    await local.mergeRemote(items);
    return items
        .map((item) => local.updatedAtOf(item).millisecondsSinceEpoch)
        .fold<int>(since, (max, value) => value > max ? value : max);
  }
}

/// Sinkronisasi offline-first antara SQLite dan Cloud Firestore.
///
/// Alur:
/// 1. Semua perubahan ditulis ke SQLite dengan status `pending`.
/// 2. **Push** mengirim baris `pending` ke Firestore lalu menandainya `synced`.
/// 3. **Pull** mengambil dokumen yang `updatedAt`-nya lebih baru dari
///    tarikan terakhir dan menggabungkannya ke SQLite.
/// Sinkronisasi berjalan otomatis saat data berubah dan saat koneksi kembali.
class SyncService extends GetxService {
  SyncService({
    required AppDatabase database,
    required CategoryLocalSource categories,
    required ProductLocalSource products,
    required MovementLocalSource movements,
    required FirestoreRemoteSource remote,
    required ConnectivityService connectivity,
    required PreferencesService preferences,
  }) : _database = database,
       _remote = remote,
       _connectivity = connectivity,
       _prefs = preferences,
       _specs = [
         _SyncSpec<ProductCategory>(
           collection: Collections.categories,
           local: categories,
           toRemote: (c) => c.toFirestore(),
           fromRemote: ProductCategory.fromFirestore,
         ),
         _SyncSpec<Product>(
           collection: Collections.products,
           local: products,
           toRemote: (p) => p.toFirestore(),
           fromRemote: Product.fromFirestore,
         ),
         _SyncSpec<StockMovement>(
           collection: Collections.movements,
           local: movements,
           toRemote: (m) => m.toFirestore(),
           fromRemote: StockMovement.fromFirestore,
         ),
       ];

  final AppDatabase _database;
  final FirestoreRemoteSource _remote;
  final ConnectivityService _connectivity;
  final PreferencesService _prefs;
  final List<_SyncSpec<dynamic>> _specs;
  final Debouncer _pushDebouncer = Debouncer(const Duration(milliseconds: 1500));

  final RxBool isSyncing = false.obs;
  final RxInt pendingCount = 0.obs;
  final Rxn<DateTime> lastSyncedAt = Rxn<DateTime>();
  final RxnString lastError = RxnString();

  StreamSubscription<String>? _changesSub;
  Worker? _onlineWorker;
  String? _uid;

  bool get _canSync => _uid != null && _database.isOpen && _connectivity.isOnline.value;

  /// Mulai sesi sinkronisasi untuk akun [uid] dan langsung sinkron sekali.
  Future<void> start(String uid) async {
    _uid = uid;
    lastSyncedAt.value = _prefs.lastSyncedAt(uid);
    await _changesSub?.cancel();
    _changesSub = _database.changes.listen((_) {
      refreshPendingCount();
      _pushDebouncer.run(syncNow);
    });
    _onlineWorker?.dispose();
    _onlineWorker = ever<bool>(_connectivity.isOnline, (online) {
      if (online) syncNow();
    });
    await refreshPendingCount();
    await syncNow();
  }

  /// Hentikan sinkronisasi (saat keluar akun).
  Future<void> stop() async {
    _pushDebouncer.dispose();
    await _changesSub?.cancel();
    _changesSub = null;
    _onlineWorker?.dispose();
    _onlineWorker = null;
    _uid = null;
    pendingCount.value = 0;
    lastSyncedAt.value = null;
    lastError.value = null;
  }

  Future<void> refreshPendingCount() async {
    if (!_database.isOpen) return;
    var total = 0;
    for (final spec in _specs) {
      total += await spec.local.pendingCount();
    }
    pendingCount.value = total;
  }

  /// Push lalu pull. Mengembalikan `true` jika berhasil.
  Future<bool> syncNow() async {
    final uid = _uid;
    if (!_canSync || uid == null) return false;
    if (isSyncing.value) return false;
    isSyncing.value = true;
    try {
      for (final spec in _specs) {
        await spec.push(_remote, uid);
      }
      for (final spec in _specs) {
        final since = _prefs.lastPulledAt(uid, spec.collection);
        final latest = await spec.pull(_remote, uid, since);
        if (latest > since) await _prefs.setLastPulledAt(uid, spec.collection, latest);
      }
      final now = DateTime.now();
      lastSyncedAt.value = now;
      await _prefs.setLastSyncedAt(uid, now);
      lastError.value = null;
      return true;
    } catch (error) {
      lastError.value = AppException.from(error).message;
      return false;
    } finally {
      isSyncing.value = false;
      await refreshPendingCount();
    }
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
