import 'package:shared_preferences/shared_preferences.dart';

/// Guarda y recupera la lista de IDs de películas favoritas
/// usando almacenamiento local del dispositivo (SharedPreferences),
/// de modo que los favoritos sobrevivan al cerrar la app.
class FavoritesService {
  static const _key = 'favorite_movie_ids';

  Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    return list.toSet();
  }

  Future<void> saveFavorites(Set<String> favoriteIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, favoriteIds.toList());
  }
}
