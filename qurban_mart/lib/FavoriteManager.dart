import 'services/favorite_service.dart';

class FavoriteManager {
  static final FavoriteService _service = FavoriteService();

  // Cache in-memory untuk UI sinkronus, disinkronkan dengan Supabase
  static List<Map<String, dynamic>> favoriteList = [];
  static Set<String> favoriteIds = {};

  static Future<void> loadFavorites() async {
    try {
      final animals = await _service.getFavoriteAnimals();
      favoriteList = animals.map((a) => a.toLegacyMap()).toList();
      favoriteIds = animals.map((a) => a.id).where((id) => id.isNotEmpty).toSet();
    } catch (_) {}
  }

  static void toggleFavorite(Map<String, dynamic> animal) {
    final animalId = (animal['id'] ?? '').toString();
    final isExist = isFavorite(animal);

    if (isExist) {
      favoriteList.removeWhere((item) =>
          (animalId.isNotEmpty && item['id'] == animalId) ||
          item['name'] == animal['name']);
      if (animalId.isNotEmpty) favoriteIds.remove(animalId);
    } else {
      favoriteList.add(animal);
      if (animalId.isNotEmpty) favoriteIds.add(animalId);
    }

    if (animalId.isNotEmpty) {
      _service
          .toggleFavorite(animalId, currentlyFavorite: isExist)
          .catchError((_) => !isExist);
    }
  }

  static bool isFavorite(Map<String, dynamic> animal) {
    final animalId = (animal['id'] ?? '').toString();
    if (animalId.isNotEmpty && favoriteIds.contains(animalId)) {
      return true;
    }
    return favoriteList.any((item) => item['name'] == animal['name']);
  }
}
