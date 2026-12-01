
import 'package:get/get.dart';

import '../controllers/watchlist_controller.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class WatchlistBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StorageService>(
      () => StorageService(),
    );

    Get.lazyPut<WatchlistController>(
      () => WatchlistController(
        Get.find<ApiService>(),
        Get.find<StorageService>(),
      ),
    );
  }
}
