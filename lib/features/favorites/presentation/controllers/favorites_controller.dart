import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final favoritesControllerProvider =
    AutoDisposeAsyncNotifierProvider<FavoritesController, Set<String>>(
      FavoritesController.new,
    );

class FavoritesController extends AutoDisposeAsyncNotifier<Set<String>> {
  static const String _prefsKey = 'favorite_place_ids';

  @override
  Future<Set<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_prefsKey) ?? <String>[];
    return stored.toSet();
  }

  Future<void> toggleFavorite(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = Set<String>.from(state.value ?? <String>{});
    if (current.contains(placeId)) {
      current.remove(placeId);
    } else {
      current.add(placeId);
    }
    state = AsyncValue.data(current);
    await prefs.setStringList(_prefsKey, current.toList());
  }

  bool isFavorite(String placeId) {
    final current = state.value ?? <String>{};
    return current.contains(placeId);
  }
}
