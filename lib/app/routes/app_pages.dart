
import 'package:get/get.dart';

import '../bindings/market_binding.dart';
import '../bindings/detail_binding.dart';
import '../views/home_view.dart';
import '../views/detail_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: MarketBinding(),
    ),
    GetPage(
      name: AppRoutes.detail,
      page: () => const DetailView(),
      binding: DetailBinding(),
    ),
  ];
}
