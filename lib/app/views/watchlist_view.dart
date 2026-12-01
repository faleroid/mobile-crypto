
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/watchlist_controller.dart';
import '../routes/app_routes.dart';

class WatchlistView extends GetView<WatchlistController> {
  const WatchlistView({super.key});

  String formatRupiah(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Watchlist',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: controller.fetchFavoriteCoins,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.favoriteCoins.isEmpty &&
            controller.favoriteIds.isNotEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.favoriteCoins.isEmpty &&
            controller.favoriteIds.isNotEmpty) {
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
                    onPressed: controller.fetchFavoriteCoins,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.favoriteIds.isEmpty) {
          return _buildEmptyState();
        }

        if (controller.favoriteCoins.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada data harga untuk koin favorit.',
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchFavoriteCoins,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.favoriteCoins.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1),
            itemBuilder: (context, index) {
              final coin = controller.favoriteCoins[index];

              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 8),
                leading: CachedNetworkImage(
                  imageUrl: coin.image,
                  width: 40,
                  height: 40,
                  errorWidget: (_, __, ___) =>
                      const Icon(Icons.currency_bitcoin),
                ),
                title: Text(
                  coin.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  coin.symbol.toUpperCase(),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatRupiah(coin.currentPrice),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          _confirmRemove(coin.id, coin.name),
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  Get.toNamed(
                    AppRoutes.detail,
                    arguments: coin.id,
                  );
                },
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 72,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Watchlist masih kosong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan cryptocurrency favorit '
              'untuk memantaunya di sini.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.offAllNamed(AppRoutes.home);
              },
              child: const Text('Jelajahi Market'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmRemove(String coinId, String coinName) {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus dari Watchlist?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus $coinName '
          'dari Watchlist?',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await controller.removeFavorite(coinId);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
