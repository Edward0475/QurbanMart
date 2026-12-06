import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/animal_model.dart';

class FavoriteService {
  final SupabaseClient _client;

  FavoriteService({SupabaseClient? client}) : _client = client ?? supabase;

  String? get _userId => _client.auth.currentUser?.id;

  static bool toggleLocalSet(Set<String> ids, String animalId) {
    if (ids.contains(animalId)) {
      ids.remove(animalId);
      return false;
    }
    ids.add(animalId);
    return true;
  }

  Future<Set<String>> getFavoriteAnimalIds() async {
    final uid = _userId;
    if (uid == null) return <String>{};

    final rows = await _client
        .from('favorites')
        .select('animal_id')
        .eq('user_id', uid);

    return (rows as List)
        .map((e) => (e as Map)['animal_id'].toString())
        .toSet();
  }

  Future<List<AnimalModel>> getFavoriteAnimals() async {
    final uid = _userId;
    if (uid == null) return <AnimalModel>[];

    final rows = await _client
        .from('favorites')
        .select('animals(*)')
        .eq('user_id', uid)
        .order('created_at', ascending: false);

    final animals = <AnimalModel>[];
    for (final row in (rows as List)) {
      final map = Map<String, dynamic>.from(row as Map);
      if (map['animals'] is Map) {
        animals.add(
          AnimalModel.fromMap(Map<String, dynamic>.from(map['animals'] as Map)),
        );
      }
    }
    return animals;
  }

  Future<bool> toggleFavorite(
    String animalId, {
    required bool currentlyFavorite,
  }) async {
    final uid = _userId;
    if (uid == null) throw StateError('Silakan masuk untuk menyimpan favorit.');

    if (currentlyFavorite) {
      await _client
          .from('favorites')
          .delete()
          .match({'user_id': uid, 'animal_id': animalId});
      return false;
    } else {
      await _client.from('favorites').upsert(
        {'user_id': uid, 'animal_id': animalId},
        onConflict: 'user_id,animal_id',
        ignoreDuplicates: true,
      );
      return true;
    }
  }
}
