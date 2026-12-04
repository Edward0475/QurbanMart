import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static void validate(String urlValue, String anonKeyValue) {
    if (urlValue.trim().isEmpty || anonKeyValue.trim().isEmpty) {
      throw StateError(
        'Missing SUPABASE_URL or SUPABASE_ANON_KEY. Pass them via --dart-define.',
      );
    }
  }

  static Future<void> initialize() async {
    validate(url, anonKey);
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }
}

SupabaseClient get supabase => Supabase.instance.client;
