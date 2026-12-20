import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../../models/user_profile.dart';

/// Nama koleksi Firestore di bawah `users/{uid}`.
abstract final class Collections {
  static const String users = 'users';
  static const String categories = 'categories';
  static const String products = 'products';
  static const String movements = 'movements';
}

/// Dokumen mentah dari Firestore: (id, data).
typedef RemoteDoc = (String id, Map<String, dynamic> data);

/// Akses Cloud Firestore. Semua data pengguna disimpan di `users/{uid}/...`
/// sehingga aturan keamanan cukup satu: pengguna hanya boleh mengakses
/// dokumen miliknya sendiri.
class FirestoreRemoteSource {
  FirestoreRemoteSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// Firestore membatasi satu batch maksimal 500 operasi.
  static const int _batchLimit = 450;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(Collections.users).doc(uid);

  CollectionReference<Map<String, dynamic>> _collection(String uid, String name) =>
      _userDoc(uid).collection(name);

  // ---------- Profil ----------

  Future<void> saveProfile(UserProfile profile) =>
      _userDoc(profile.uid)
          .set(profile.toJson(), SetOptions(merge: true))
          .timeout(AppConstants.networkTimeout);

  Future<UserProfile?> fetchProfile(String uid) async {
    final snapshot = await _userDoc(uid).get().timeout(AppConstants.networkTimeout);
    final data = snapshot.data();
    if (data == null) return null;
    return UserProfile.fromJson({...data, 'uid': uid});
  }

  // ---------- Sinkronisasi ----------

  /// Kirim banyak dokumen sekaligus (create/update/soft-delete = `set` merge).
  Future<void> upsertMany(String uid, String collection, List<RemoteDoc> docs) async {
    for (var start = 0; start < docs.length; start += _batchLimit) {
      final chunk = docs.skip(start).take(_batchLimit);
      final batch = _firestore.batch();
      for (final (id, data) in chunk) {
        batch.set(_collection(uid, collection).doc(id), data, SetOptions(merge: true));
      }
      await batch.commit().timeout(AppConstants.networkTimeout);
    }
  }

  /// Ambil dokumen yang berubah setelah [sinceMillis] (pull inkremental).
  Future<List<RemoteDoc>> fetchUpdatedSince(String uid, String collection, int sinceMillis) async {
    final snapshot = await _collection(
      uid,
      collection,
    ).where('updatedAt', isGreaterThan: sinceMillis).get().timeout(AppConstants.networkTimeout);
    return snapshot.docs.map((doc) => (doc.id, doc.data())).toList();
  }
}
