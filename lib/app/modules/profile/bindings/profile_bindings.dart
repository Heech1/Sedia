import 'package:get/get.dart';

import '../controllers/edit_profile_controller.dart';
import '../controllers/notification_settings_controller.dart';

class EditProfileBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => EditProfileController(Get.find()));
}

class NotificationSettingsBinding extends Bindings {
  @override
  void dependencies() =>
      Get.lazyPut(() => NotificationSettingsController(Get.find(), Get.find(), Get.find()));
}
