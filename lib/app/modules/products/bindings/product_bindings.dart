import 'package:get/get.dart';

import '../controllers/product_detail_controller.dart';
import '../controllers/product_form_controller.dart';

class ProductDetailBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => ProductDetailController(Get.find(), Get.find(), Get.find()));
}

class ProductFormBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => ProductFormController(Get.find(), Get.find()));
}
