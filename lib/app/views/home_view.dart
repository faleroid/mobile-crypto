
import 'package:cryptotrack/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../controllers/market_controller.dart';
import '../models/coin_model.dart';

class HomeView extends GetView<MarketController> {
  const HomeView({super.key});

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
        title: const Text(
          'CryptoTrack',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: controller.refreshMarkets,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh market',
          ),
          IconButton(
            onPressed: () {
              Get.toNamed(AppRoutes.watchlist);
            },
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Watchlist',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: controller.searchCoins,
              decoration: InputDecoration(
                hintText: 'Search cryptocurrency...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          // Market summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Top Cryptocurrency',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${controller.coins.length} koin',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Market list
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshMarkets,
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.coins.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 220),
                      Center(child: CircularProgressIndicator()),
                      SizedBox(height: 16),
                      Center(child: Text('Memuat data market...')),
                    ],
                  );
                }

                if (controller.errorMessage.value.isNotEmpty &&
                    controller.coins.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 160),
                      const Icon(
                        Icons.cloud_off,
                        size: 56,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            controller.errorMessage.value,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.fetchMarkets(
                            forceRefresh: true,
                          ),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba lagi'),
                        ),
                      ),
                    ],
                  );
                }

                final coins = controller.filteredCoins;

                if (coins.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 160),
                      Icon(
                        Icons.search_off,
                        size: 56,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Center(child: Text('Tidak ditemukan')),
                    ],
                  );
                }

                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: coins.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final coin = coins[index];
                    return InkWell(
                      onTap: () {
                        Get.toNamed(
                          AppRoutes.detail,
                          arguments: coin.id,
                        );
                      },
                      child: _buildCoinItem(coin),
                    );
                  },
                );
              }),
            ),
          ),

          // CoinGecko attribution
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Data provided by CoinGecko',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinItem(CoinModel coin) {
    final isPositive = coin.priceChangePercentage24h >= 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${coin.marketCapRank}',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CachedNetworkImage(
            imageUrl: coin.image,
            width: 36,
            height: 36,
            placeholder: (_, __) => const SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            errorWidget: (_, __, ___) =>
                const Icon(Icons.currency_bitcoin, size: 36),
          ),
        ],
      ),
      title: Text(
        coin.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Row(
        children: [
          Text(coin.symbol.toUpperCase()),
          const SizedBox(width: 8),
          Text(
            '${isPositive ? '+' : ''}${coin.priceChangePercentage24h.toStringAsFixed(2)}%',
            style: TextStyle(
              color: isPositive ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              formatRupiah(coin.currentPrice),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            'MCap ${formatCompact(coin.marketCap)}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
