import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/user_profile.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_feedback.dart';

class ProfileController extends GetxController {
  ProfileController(this._auth);

  final AuthService _auth;

  final RxBool isLoggingOut = false.obs;

  Rxn<UserProfile> get profile => _auth.profile;

  void openEditProfile() => Get.toNamed<void>(Routes.editProfile);
  void openCategories() => Get.toNamed<void>(Routes.categories);
  void openAbout() => Get.toNamed<void>(Routes.about);

  Future<void> logout() async {
    final confirmed = await AppDialogs.confirm(
      title: 'Keluar dari akun?',
      message: 'Kamu bisa masuk lagi kapan saja dengan akun yang sama.',
      confirmLabel: 'Keluar',
      icon: LucideIcons.logOut,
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
