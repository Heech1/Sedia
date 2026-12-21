import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_feedback.dart';

/// Alur "Lanjutkan dengan Google", dipakai bersama halaman Masuk dan Daftar.
mixin GoogleSignInMixin on GetxController {
  final RxBool isGoogleLoading = false.obs;

  AuthService get authService => Get.find<AuthService>();

  Future<void> signInWithGoogle() async {
    if (isGoogleLoading.value) return;
    isGoogleLoading.value = true;
    try {
      final outcome = await authService.signInWithGoogle();
      if (outcome == GoogleSignInOutcome.cancelled) return;
      await Get.offAllNamed<void>(Routes.home);
      if (outcome == GoogleSignInOutcome.created) {
        AppSnackbar.info('Akun dibuat. Nama toko bisa diubah di menu Profil.');
      }
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      isGoogleLoading.value = false;
    }
  }
}
