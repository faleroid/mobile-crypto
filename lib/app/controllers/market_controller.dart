
import 'package:get/get.dart';

import '../models/coin_model.dart';
import '../services/api_service.dart';

class MarketController extends GetxController {
  final ApiService apiService;

  MarketController(this.apiService);
  
  final RxList<CoinModel> coins = <CoinModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString debouncedQuery = ''.obs;

  bool hasLoaded = false;
  Worker? _searchWorker;

  @override
  void onInit() {
    super.onInit();

    _searchWorker = debounce(
      searchQuery,
      (query) { debouncedQuery.value = query; },
      time: const Duration(milliseconds: 500),
    );

    fetchMarkets();
  }

  Future<void> fetchMarkets({bool forceRefresh = false}) async {
    if (hasLoaded && !forceRefresh) return;

    if (forceRefresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }

    errorMessage.value = '';

    try {
      final result = await apiService.getMarkets(
        forceRefresh: forceRefresh,
      );

      coins.assignAll(result);
      hasLoaded = true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> refreshMarkets() async {
    await fetchMarkets(forceRefresh: true);
  }

  void searchCoins(String query) {
    searchQuery.value = query;
  }

  List<CoinModel> get filteredCoins {
    final query = debouncedQuery.value.trim().toLowerCase();

    if (query.isEmpty) { return coins.toList();}

    return coins.where((coin) {
      return 
          coin.name.toLowerCase().contains(query) ||
          coin.symbol.toLowerCase().contains(query);
    }).toList();
  }

  void clearSearch() {
    searchQuery.value = '';
    debouncedQuery.value = '';
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    super.onClose();
  }
}
