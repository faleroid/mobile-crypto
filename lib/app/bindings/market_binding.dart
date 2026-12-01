
import 'package:get/get.dart';

import '../controllers/market_controller.dart';
import '../services/api_service.dart';

class MarketBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiService>(
      () => ApiService(),
    );

    Get.lazyPut<MarketController>(
      () => MarketController(Get.find<ApiService>()),
    );
  }
}
