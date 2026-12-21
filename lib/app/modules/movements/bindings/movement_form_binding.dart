import 'package:get/get.dart';

import '../controllers/movement_form_controller.dart';

class MovementFormBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => MovementFormController(Get.find(), Get.find()));
}
