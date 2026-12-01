
import 'package:get/get.dart';

import '../models/coin_detail_model.dart';
import '../models/chart_point.dart';
import '../services/api_service.dart';

class DetailController extends GetxController {
  final ApiService apiService;

  DetailController(this.apiService);

  late String coinId;

  final Rxn<CoinDetailModel> coin = Rxn<CoinDetailModel>();
  final RxList<ChartPoint> chartPoints = <ChartPoint>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isChartLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString chartErrorMessage = ''.obs;
  final RxInt selectedDays = 1.obs;

  @override
  void onInit() {
    super.onInit();

    coinId = Get.arguments as String;

    fetchDetail();
    fetchChart();
  }

  Future<void> fetchDetail() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      coin.value = await apiService.getCoinDetail(coinId);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchChart() async {
    isChartLoading.value = true;
    chartErrorMessage.value = '';

    try {
      final result = await apiService.getMarketChart(
        coinId,
        selectedDays.value,
      );

      chartPoints.assignAll(result);
    } catch (e) {
      chartErrorMessage.value = e.toString();
    } finally {
      isChartLoading.value = false;
    }
  }

  Future<void> changeChartPeriod(int days) async {
    if (selectedDays.value == days) return;

    selectedDays.value = days;
    await fetchChart();
  }

  Future<void> refreshDetail() async {
    await Future.wait([
      fetchDetail(),
      fetchChart(),
    ]);
  }
}
