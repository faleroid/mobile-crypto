
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/detail_controller.dart';
import '../controllers/watchlist_controller.dart';
import '../models/chart_point.dart';

class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  String formatRupiah(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  String formatCompact(double value) {
    return NumberFormat.compact(locale: 'id_ID').format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Cryptocurrency'),
        actions: [
          Obx(() {
            final watchlistController =
                Get.find<WatchlistController>();

            final isFavorite =
                watchlistController.isFavorite(controller.coinId);

            return IconButton(
              onPressed: () async {
                await watchlistController.toggleFavorite(
                  controller.coinId,
                );

                Get.snackbar(
                  'Watchlist',
                  isFavorite
                      ? 'Koin dihapus dari Watchlist'
                      : 'Koin ditambahkan ke Watchlist',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null,
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.coin.value == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.coin.value == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: controller.fetchDetail,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final coin = controller.coin.value;

        if (coin == null) {
          return const Center(
            child: Text('Data cryptocurrency tidak tersedia'),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshDetail,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CachedNetworkImage(
                    imageUrl: coin.image,
                    width: 48,
                    height: 48,
                    errorWidget: (_, __, ___) =>
                        const Icon(Icons.currency_bitcoin, size: 48),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coin.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(coin.symbol.toUpperCase()),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'Harga Saat Ini',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 6),
              Text(
                formatRupiah(coin.currentPrice),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 28),

              _buildChartSection(),

              const SizedBox(height: 28),

              const Text(
                'Statistik Pasar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              _buildStatGrid(
                'High 24h',
                formatRupiah(coin.high24h),
                Icons.trending_up,
              ),
              _buildStatGrid(
                'Low 24h',
                formatRupiah(coin.low24h),
                Icons.trending_down,
              ),
              _buildStatGrid(
                'Market Cap',
                formatRupiah(coin.marketCap),
                Icons.account_balance,
              ),
              _buildStatGrid(
                'Volume 24h',
                formatRupiah(coin.totalVolume),
                Icons.bar_chart,
              ),
              _buildStatGrid(
                'Circulating Supply',
                formatCompact(coin.circulatingSupply),
                Icons.toll,
              ),

              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Data provided by CoinGecko',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildChartSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Grafik Harga',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        Obx(() {
          return Row(
            children: [1, 7, 30].map((days) {
              final selected =
                  controller.selectedDays.value == days;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${days}D'),
                  selected: selected,
                  onSelected: (_) {
                    controller.changeChartPeriod(days);
                  },
                ),
              );
            }).toList(),
          );
        }),

        const SizedBox(height: 16),

        Obx(() {
          if (controller.isChartLoading.value) {
            return const SizedBox(
              height: 220,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (controller.chartErrorMessage.value.isNotEmpty) {
            return SizedBox(
              height: 220,
              child: Center(
                child: Text(
                  controller.chartErrorMessage.value,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (controller.chartPoints.isEmpty) {
            return const SizedBox(
              height: 220,
              child: Center(
                child: Text('Data grafik tidak tersedia'),
              ),
            );
          }

          return SizedBox(
            height: 220,
            child: _buildLineChart(controller.chartPoints),
          );
        }),
      ],
    );
  }

  Widget _buildLineChart(List<ChartPoint> points) {
    final spots = points.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.price,
      );
    }).toList();

    final prices = points.map((point) => point.price);
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final range = maxPrice - minPrice;
    final padding = range == 0 ? maxPrice * 0.01 : range * 0.1;

    return LineChart(
      LineChartData(
        minY: minPrice - padding,
        maxY: maxPrice + padding,
        gridData: const FlGridData(
          show: true,
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withValues(alpha: 0.10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(
          title,
          style: const TextStyle(color: Colors.grey),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
