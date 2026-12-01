
import 'package:get/get.dart';

import '../bindings/detail_binding.dart';
import '../bindings/market_binding.dart';
import '../views/detail_view.dart';
import '../views/main_navigation_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.home,
      page: () => const MainNavigationView(),
      binding: MarketBinding(),
    ),
    GetPage(
      name: AppRoutes.detail,
      page: () => const DetailView(),
      binding: DetailBinding(),
    ),
  ];
}
