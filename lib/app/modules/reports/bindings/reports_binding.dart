import 'package:get/get.dart';

import '../../../services/report_exporter.dart';
import '../controllers/reports_controller.dart';

class ReportsBinding extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(() => ReportExporter(Get.find(), Get.find(), Get.find()))
      ..lazyPut(() => ReportsController(Get.find(), Get.find(), Get.find()));
  }
}
