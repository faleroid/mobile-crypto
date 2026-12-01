
import 'package:get/get.dart';

import '../models/coin_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class WatchlistController extends GetxController {
  final ApiService apiService;
  final StorageService storageService;

  WatchlistController(
    this.apiService,
    this.storageService,
  );

  final RxList<String> favoriteIds = <String>[].obs;
  final RxList<CoinModel> favoriteCoins = <CoinModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();

    loadFavorites();
    fetchFavoriteCoins();
  }

  void loadFavorites() {
    favoriteIds.assignAll(
      storageService.getWatchlist(),
    );
  }

  Future<void> toggleFavorite(String coinId) async {
    if (favoriteIds.contains(coinId)) {
      await storageService.removeFromWatchlist(coinId);
    } else {
      await storageService.addToWatchlist(coinId);
    }

    loadFavorites();
    await fetchFavoriteCoins();
  }

  bool isFavorite(String coinId) {
    return favoriteIds.contains(coinId);
  }

  Future<void> fetchFavoriteCoins() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (favoriteIds.isEmpty) {
        favoriteCoins.clear();
        return;
      }

      final allCoins = await apiService.getMarkets();

      favoriteCoins.assignAll(
        allCoins.where(
          (coin) => favoriteIds.contains(coin.id),
        ),
      );
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeFavorite(String coinId) async {
    await storageService.removeFromWatchlist(coinId);

    loadFavorites();

    favoriteCoins.removeWhere(
      (coin) => coin.id == coinId,
    );
  }
}
