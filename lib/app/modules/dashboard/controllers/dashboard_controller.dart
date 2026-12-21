import 'package:get/get.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/user_profile.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';

/// Beranda sementara: sapaan, nama toko, dan pintasan catat stok.
/// Ringkasan stok dan grafik menyusul.
class DashboardController extends GetxController {
  DashboardController(this._auth);

  final AuthService _auth;

  Rxn<UserProfile> get profile => _auth.profile;

  String get greeting => '${Formatters.greeting()}, ${profile.value?.firstName ?? ''}'.trim();

  void recordMovement() => Get.toNamed<void>(Routes.movementForm);
}
