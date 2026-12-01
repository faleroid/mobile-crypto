
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/services/storage_service.dart';
import 'app/controllers/watchlist_controller.dart';
import 'app/services/api_service.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  Get.put<ApiService>(ApiService(), permanent: true);

  Get.put<StorageService>(
    StorageService(),
    permanent: true,
  );

  Get.put<WatchlistController>(
    WatchlistController(
      Get.find<ApiService>(),
      Get.find<StorageService>(),
    ),
    permanent: true,
  );

  runApp(const CryptoTrackApp());
}

class CryptoTrackApp extends StatelessWidget {
  const CryptoTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CryptoTrack',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
        ),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
    );
  }
}
