import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../services/preferences_service.dart';

/// Menentukan halaman pertama: Beranda (sudah login), Onboarding
/// (pertama kali), atau Masuk.
class SplashController extends GetxController {
  SplashController(this._auth, this._prefs);

  final AuthService _auth;
  final PreferencesService _prefs;

  static const Duration _minimumSplash = Duration(milliseconds: 900);

  @override
  void onReady() {
    super.onReady();
    _route();
  }

  Future<void> _route() async {
    try {
      final results = await Future.wait<Object?>([
        _auth.waitForSavedLogin(),
        Future<void>.delayed(_minimumSplash),
      ]);
      if (results.first != null) {
        await _auth.restoreSession();
        await Get.offAllNamed<void>(Routes.home);
      } else if (!_prefs.onboardingSeen) {
        await Get.offAllNamed<void>(Routes.onboarding);
      } else {
        await Get.offAllNamed<void>(Routes.login);
      }
    } catch (_) {
      await Get.offAllNamed<void>(Routes.login);
    }
  }
}
