import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/user_profile.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../services/connectivity_service.dart';
import '../../../services/sync_service.dart';
import '../../../widgets/app_feedback.dart';

class ProfileController extends GetxController {
  ProfileController(this._auth, this._sync, this._connectivity);

  final AuthService _auth;
  final SyncService _sync;
  final ConnectivityService _connectivity;

  final RxBool isLoggingOut = false.obs;

  Rxn<UserProfile> get profile => _auth.profile;
  RxBool get isSyncing => _sync.isSyncing;
  RxInt get pendingCount => _sync.pendingCount;
  Rxn<DateTime> get lastSyncedAt => _sync.lastSyncedAt;
  RxnString get lastError => _sync.lastError;
  RxBool get isOnline => _connectivity.isOnline;

  Future<void> syncNow() async {
    if (!isOnline.value) {
      AppSnackbar.info('Kamu sedang offline. Data akan disinkronkan saat internet kembali.');
      return;
    }
    final ok = await _sync.syncNow();
    if (ok) {
      AppSnackbar.success('Data sudah tersinkron');
    } else if (lastError.value != null) {
      AppSnackbar.error(lastError.value!);
    }
  }

  void openEditProfile() => Get.toNamed<void>(Routes.editProfile);
  void openCategories() => Get.toNamed<void>(Routes.categories);
  void openReports() => Get.toNamed<void>(Routes.reports);
  void openRestock() => Get.toNamed<void>(Routes.restock);
  void openNotificationSettings() => Get.toNamed<void>(Routes.notificationSettings);
  void openAbout() => Get.toNamed<void>(Routes.about);

  Future<void> logout() async {
    // Peringatkan bila masih ada data yang belum terkirim ke cloud.
    final pending = pendingCount.value;
    final confirmed = await AppDialogs.confirm(
      title: 'Keluar dari akun?',
      message: pending > 0
          ? '$pending perubahan belum tersinkron dan akan hilang dari HP ini. Sambungkan internet dulu agar aman.'
          : 'Data tetap tersimpan di cloud. Kamu bisa masuk lagi kapan saja.',
      confirmLabel: 'Keluar',
      icon: LucideIcons.logOut,
      isDanger: pending > 0,
    );
    if (!confirmed) return;

    isLoggingOut.value = true;
    try {
      await _auth.logout();
      await Get.offAllNamed<void>(Routes.login);
    } catch (error) {
      AppSnackbar.error(AppException.from(error).message);
    } finally {
      isLoggingOut.value = false;
    }
  }
}
