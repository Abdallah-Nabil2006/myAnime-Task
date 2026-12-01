import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class FavouritesService {
  final AuthService _authService;

  FavouritesService({AuthService? authService})
      : _authService = authService ?? AuthService();

  Future<String?> _getFavKey() async {
    final username = await _authService.getCurrentUser();
    if (username == null || username.isEmpty) return null;
    return 'fav_$username';
  }

  Future<List<String>> getFavouriteIds() async {
    final key = await _getFavKey();
    if (key == null) return [];
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  Future<bool> isFavourite(String animeId) async {
    final favs = await getFavouriteIds();
    return favs.contains(animeId);
  }

  Future<bool> toggleFavourite(String animeId) async {
    final key = await _getFavKey();
    if (key == null) return false;
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList(key) ?? [];

    bool isNowFav;
    if (favs.contains(animeId)) {
      favs.remove(animeId);
      isNowFav = false;
    } else {
      favs.add(animeId);
      isNowFav = true;
    }

    await prefs.setStringList(key, favs);
    return isNowFav;
  }
}
