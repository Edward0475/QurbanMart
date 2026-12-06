import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/animal_model.dart';
import '../models/farm_model.dart';

class CatalogService {
  final SupabaseClient _client;

  CatalogService({SupabaseClient? client}) : _client = client ?? supabase;

  static String sanitizeSearchQuery(String raw) {
    return raw
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }

  Future<List<FarmModel>> getFarms() async {
    final rows = await _client
        .from('farms')
        .select()
        .order('rating', ascending: false);

    return (rows as List)
        .map((e) => FarmModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<AnimalModel>> searchAnimals({
    String query = '',
    String category = 'Semua',
  }) async {
    var builder = _client.from('animals').select().gt('stock', 0);

    if (category != 'Semua' && category.trim().isNotEmpty) {
      builder = builder.eq('category', category);
    }

    final sanitized = sanitizeSearchQuery(query);
    if (sanitized.isNotEmpty) {
      builder = builder.or('name.ilike.%$sanitized%,location.ilike.%$sanitized%');
    }

    final rows = await builder.order('created_at', ascending: false);
    return (rows as List)
        .map((e) => AnimalModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<AnimalModel>> getAnimalsByFarm(String farmId) async {
    final rows = await _client
        .from('animals')
        .select()
        .eq('farm_id', farmId)
        .gt('stock', 0)
        .order('price', ascending: true);

    return (rows as List)
        .map((e) => AnimalModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
