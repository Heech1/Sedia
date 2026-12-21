import 'package:sqflite/sqflite.dart';

import '../../models/enums.dart';
import 'app_database.dart';

/// Kerangka bersama untuk tabel lokal yang disinkronkan ke Firestore.
///
/// Turunan cukup menentukan nama tabel dan cara konversi model; operasi
/// sinkronisasi (ambil pending, tandai tersinkron, gabung data remote)
/// ditulis sekali di sini dan dipakai ulang oleh semua tabel.
abstract class SyncableLocalSource<T> {
  SyncableLocalSource(this.database);

  final AppDatabase database;

  String get table;
  T fromDb(Map<String, Object?> row);
  Map<String, Object?> toDb(T item);
  String idOf(T item);
  DateTime updatedAtOf(T item);

  /// Dipanggil saat data remote menimpa baris lokal; turunan bisa
  /// mempertahankan kolom yang hanya ada di perangkat.
  T keepLocalFields(T remote, T local) => remote;

  Database get db => database.db;

  Future<void> upsert(T item, {DatabaseExecutor? txn}) async {
    await (txn ?? db).insert(table, toDb(item), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<T?> findById(String id) async {
    final rows = await db.query(table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : fromDb(rows.first);
  }

  /// Baris yang belum terkirim ke server.
  Future<List<T>> pending() async {
    final rows = await db.query(table, where: 'sync_status = ?', whereArgs: [SyncStatus.pending.value]);
    return rows.map(fromDb).toList();
  }

  Future<int> pendingCount() async {
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM $table WHERE sync_status = ?', [
      SyncStatus.pending.value,
    ]);
    return (result.first['c'] as int?) ?? 0;
  }

  /// Tandai tersinkron hanya jika baris belum diubah lagi sejak dikirim.
  Future<void> markSynced(List<T> items) async {
    if (items.isEmpty) return;
    final batch = db.batch();
    for (final item in items) {
      batch.update(
        table,
        {'sync_status': SyncStatus.synced.value},
        where: 'id = ? AND updated_at = ?',
        whereArgs: [idOf(item), updatedAtOf(item).millisecondsSinceEpoch],
      );
    }
    await batch.commit(noResult: true);
  }

  /// Gabungkan data dari server. Aturan: versi dengan `updatedAt` terbaru
  /// menang, dan perubahan lokal yang belum terkirim tidak ditimpa.
  /// Mengembalikan jumlah baris yang berubah.
  Future<int> mergeRemote(List<T> remoteItems) async {
    if (remoteItems.isEmpty) return 0;
    var changed = 0;
    await db.transaction((txn) async {
      for (final remote in remoteItems) {
        final rows = await txn.query(table, where: 'id = ?', whereArgs: [idOf(remote)], limit: 1);
        if (rows.isEmpty) {
          await upsert(remote, txn: txn);
          changed++;
          continue;
        }
        final local = fromDb(rows.first);
        final localPending = rows.first['sync_status'] == SyncStatus.pending.value;
        final remoteNewer = updatedAtOf(remote).isAfter(updatedAtOf(local));
        if (remoteNewer && !localPending) {
          await upsert(keepLocalFields(remote, local), txn: txn);
          changed++;
        }
      }
    });
    if (changed > 0) database.notify([table]);
    return changed;
  }
}
