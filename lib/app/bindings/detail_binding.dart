
import 'package:get/get.dart';

import '../controllers/detail_controller.dart';
import '../services/api_service.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailController>(
      () => DetailController(Get.find<ApiService>()),
    );
  }
}
