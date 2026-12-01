
import 'package:dio/dio.dart';

import '../models/coin_model.dart';
import '../models/coin_detail_model.dart';
import '../models/chart_point.dart';
import 'api_config.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'x-cg-demo-api-key': ApiConfig.apiKey,
        },
      ),
    );
  }

  Future<List<CoinModel>> getMarkets() async {
    try {
      final response = await _dio.get(
        '/coins/markets',
        queryParameters: {
          'vs_currency': ApiConfig.currency,
          'order': 'market_cap_desc',
          'per_page': 50,
          'page': 1,
          'sparkline': false,
        },
      );

      final List<dynamic> data = response.data;

      return data.map((json) => CoinModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // F3: Mengambil informasi detail sebuah koin.
  Future<CoinDetailModel> getCoinDetail(String coinId) async {
    try {
      final response = await _dio.get(
        '/coins/$coinId',
        queryParameters: {
          'localization': false,
          'tickers': false,
          'market_data': true,
          'community_data': false,
          'developer_data': false,
        },
      );

      return CoinDetailModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // F3: Mengambil riwayat harga untuk grafik.
  Future<List<ChartPoint>> getMarketChart(
    String coinId,
    int days,
  ) async {
    try {
      final response = await _dio.get(
        '/coins/$coinId/market_chart',
        queryParameters: { 'vs_currency': ApiConfig.currency, 'days': days },
      );

      final List<dynamic> prices = response.data['prices'];

      return prices
          .map((item) => ChartPoint.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    final statusCode = error.response?.statusCode;

    if (statusCode == 429) {
      return 'Too many requests. Please try again later.';
    }

    if (statusCode == 401) {
      return 'Your Access is Not authorized.';
    }

    if (statusCode == 403) {
      return 'Your Access is Forbidden.';
    }

    if (statusCode == 404) {
      return 'Data is Not Found.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Please check your internet connection and try again.';
    }

    if (error.type == DioExceptionType.connectionError) {
      return 'Failed to connect to the server. Please try again.';
    }

    return 'An error occurred while fetching data. Please try again.';
  }
}
