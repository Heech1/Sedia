import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../data/datasources/local/app_database.dart';
import '../data/datasources/remote/firestore_remote_source.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/category_repository.dart';
import 'notification_service.dart';
import 'preferences_service.dart';
import 'stock_alert_service.dart';
import 'sync_service.dart';

/// Hasil percobaan masuk dengan Google.
enum GoogleSignInOutcome {
  /// Pengguna menutup pemilih akun.
  cancelled,

  /// Akun lama: profil diambil dari server.
  signedIn,

  /// Akun baru: profil dibuat dari nama akun Google.
  created,
}

/// Mengelola akun (Firebase Auth) dan sesi pengguna.
///
/// Sesi = database lokal akun tersebut terbuka + sinkronisasi + peringatan
/// stok berjalan. Firebase Auth menyimpan login di perangkat, sehingga
/// sesi otomatis dipulihkan saat aplikasi dibuka lagi.
class AuthService extends GetxService {
  AuthService({
    required FirebaseAuth auth,
    required FirestoreRemoteSource remote,
    required PreferencesService preferences,
    required AppDatabase database,
    required SyncService sync,
    required StockAlertService stockAlert,
    required NotificationService notifications,
    required CategoryRepository categories,
  }) : _auth = auth,
       _remote = remote,
       _prefs = preferences,
       _database = database,
       _sync = sync,
       _stockAlert = stockAlert,
       _notifications = notifications,
       _categories = categories;

  final FirebaseAuth _auth;
  final FirestoreRemoteSource _remote;
  final PreferencesService _prefs;
  final AppDatabase _database;
  final SyncService _sync;
  final StockAlertService _stockAlert;
  final NotificationService _notifications;
  final CategoryRepository _categories;

  final Rxn<UserProfile> profile = Rxn<UserProfile>();

  bool _googleReady = false;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null && _database.isOpen;

  /// Tunggu Firebase selesai memulihkan login yang tersimpan.
  Future<User?> waitForSavedLogin() => _auth.authStateChanges().first;

  Future<void> register({
    required String ownerName,
    required String storeName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth
          .createUserWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(AppConstants.networkTimeout);
      final user = credential.user!;
      await user.updateDisplayName(ownerName.trim());
      final newProfile = UserProfile(
        uid: user.uid,
        ownerName: ownerName.trim(),
        storeName: storeName.trim(),
        email: email.trim(),
        createdAt: DateTime.now(),
      );
      await _remote.saveProfile(newProfile);
      await _setProfile(newProfile);
      await _startSession(user.uid, waitForSync: true);
    } catch (error) {
      throw AppException.from(error);
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      final credential = await _auth
          .signInWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(AppConstants.networkTimeout);
      final user = credential.user!;
      final remoteProfile = await _remote.fetchProfile(user.uid);
      await _setProfile(remoteProfile ?? _fallbackProfile(user));
      // Perangkat baru: tunggu data dari server sebelum mengisi kategori bawaan.
      await _startSession(user.uid, waitForSync: true);
    } catch (error) {
      throw AppException.from(error);
    }
  }

  /// Masuk (atau daftar) dengan akun Google yang ada di perangkat.
  ///
  /// Kalau email akun Google sama dengan akun email/kata sandi yang sudah
  /// ada, Firebase menggabungkannya ke akun yang sama, jadi data tetap aman.
  Future<GoogleSignInOutcome> signInWithGoogle() async {
    try {
      final google = await _google();
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AppException('Gagal masuk dengan Google. Coba lagi.');

      final credential = await _auth
          .signInWithCredential(GoogleAuthProvider.credential(idToken: idToken))
          .timeout(AppConstants.networkTimeout);
      final user = credential.user!;

      var outcome = GoogleSignInOutcome.signedIn;
      var userProfile = await _remote.fetchProfile(user.uid);
      if (userProfile == null) {
        final ownerName = user.displayName ?? account.displayName ?? 'Pemilik Toko';
        userProfile = UserProfile(
          uid: user.uid,
          ownerName: ownerName,
          storeName: 'Toko ${ownerName.split(' ').first}',
          email: user.email ?? account.email,
          createdAt: DateTime.now(),
        );
        await _remote.saveProfile(userProfile);
        outcome = GoogleSignInOutcome.created;
      }
      await _setProfile(userProfile);
      await _startSession(user.uid, waitForSync: true);
      return outcome;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return GoogleSignInOutcome.cancelled;
      throw const AppException('Gagal masuk dengan Google. Pastikan ada akun Google di HP ini.');
    } catch (error) {
      throw AppException.from(error);
    }
  }

  Future<GoogleSignIn> _google() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize(serverClientId: AppConstants.googleServerClientId);
      _googleReady = true;
    }
    return google;
  }

  /// Pulihkan sesi dari login tersimpan (dipanggil Splash, bisa offline).
  Future<void> restoreSession() async {
    final user = currentUser;
    if (user == null) return;
    final cached = _prefs.cachedProfile;
    profile.value = (cached != null && cached.uid == user.uid) ? cached : _fallbackProfile(user);
    await _startSession(user.uid, waitForSync: false);
    unawaited(_refreshProfileInBackground(user.uid));
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim()).timeout(AppConstants.networkTimeout);
    } catch (error) {
      throw AppException.from(error);
    }
  }

  Future<void> updateProfile({required String ownerName, required String storeName}) async {
    final current = profile.value;
    if (current == null) return;
    final updated = current.copyWith(ownerName: ownerName.trim(), storeName: storeName.trim());
    try {
      await _remote.saveProfile(updated);
      await currentUser?.updateDisplayName(updated.ownerName);
    } catch (error) {
      throw AppException.from(error);
    }
    await _setProfile(updated);
  }

  Future<void> logout() async {
    await _sync.stop();
    await _stockAlert.stop();
    await _notifications.cancelAll();
    await _database.close();
    await _prefs.clearProfile();
    await _auth.signOut();
    // Agar pemilih akun Google muncul lagi saat masuk berikutnya.
    if (_googleReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    profile.value = null;
  }

  Future<void> _startSession(String uid, {required bool waitForSync}) async {
    await _database.open(uid);
    final sync = _sync.start(uid);
    if (waitForSync) {
      await sync;
    } else {
      unawaited(sync);
    }
    // Akun baru, atau perangkat baru yang tarikan datanya kosong.
    await _categories.seedDefaultsIfEmpty();
    await _stockAlert.start();
  }

  Future<void> _setProfile(UserProfile value) async {
    profile.value = value;
    await _prefs.cacheProfile(value);
  }

  Future<void> _refreshProfileInBackground(String uid) async {
    try {
      final remoteProfile = await _remote.fetchProfile(uid);
      if (remoteProfile != null) await _setProfile(remoteProfile);
    } catch (_) {
      // Offline: tetap pakai profil tersimpan.
    }
  }

  UserProfile _fallbackProfile(User user) => UserProfile(
    uid: user.uid,
    ownerName: user.displayName ?? 'Pemilik Toko',
    storeName: 'Toko Saya',
    email: user.email ?? '',
    createdAt: user.metadata.creationTime ?? DateTime.now(),
  );
}
