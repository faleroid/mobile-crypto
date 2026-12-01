
import 'package:get_storage/get_storage.dart';

class StorageService {
  final GetStorage _storage = GetStorage();

  static const String _watchlistKey = 'watchlist';

  List<String> getWatchlist() {
    final data = _storage.read<List>(_watchlistKey) ?? [];

    return data.map((item) => item.toString()).toList();
  }

  Future<void> addToWatchlist(String coinId) async {
    final watchlist = getWatchlist();

    if (!watchlist.contains(coinId)) {
      watchlist.add(coinId);
      await _storage.write(_watchlistKey, watchlist);
    }
  }

  Future<void> removeFromWatchlist(String coinId) async {
    final watchlist = getWatchlist();

    watchlist.remove(coinId);

    await _storage.write(_watchlistKey, watchlist);
  }

  bool isFavorite(String coinId) {
    return getWatchlist().contains(coinId);
  }
}
