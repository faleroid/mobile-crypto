
class CoinDetailModel {
  final String id;
  final String name;
  final String symbol;
  final String image;
  final double currentPrice;
  final double high24h;
  final double low24h;
  final double marketCap;
  final double totalVolume;
  final double circulatingSupply;

  const CoinDetailModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.image,
    required this.currentPrice,
    required this.high24h,
    required this.low24h,
    required this.marketCap,
    required this.totalVolume,
    required this.circulatingSupply,
  });

  factory CoinDetailModel.fromJson(Map<String, dynamic> json) {
    final marketData = json['market_data'] as Map<String, dynamic>? ?? {};
    final currentPrice = marketData['current_price'] as Map<String, dynamic>? ?? {};
    final high24h = marketData['high_24h'] as Map<String, dynamic>? ?? {};
    final low24h = marketData['low_24h'] as Map<String, dynamic>? ?? {};
    final marketCap = marketData['market_cap'] as Map<String, dynamic>? ?? {};
    final totalVolume = marketData['total_volume'] as Map<String, dynamic>? ?? {};
    final imageData = json['image'] as Map<String, dynamic>? ?? {};

    return CoinDetailModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      symbol: json['symbol'] ?? '',
      image: imageData['large'] ?? '',
      currentPrice: (currentPrice['idr'] as num?)?.toDouble() ?? 0,
      high24h: (high24h['idr'] as num?)?.toDouble() ?? 0,
      low24h: (low24h['idr'] as num?)?.toDouble() ?? 0,
      marketCap: (marketCap['idr'] as num?)?.toDouble() ?? 0,
      totalVolume: (totalVolume['idr'] as num?)?.toDouble() ?? 0,
      circulatingSupply:
          (marketData['circulating_supply'] as num?)?.toDouble() ?? 0,
    );
  }
}
