import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_mart/core/supabase_client.dart';

void main() {
  test('SupabaseConfig throws StateError when env vars are missing', () {
    expect(() => SupabaseConfig.validate('', ''), throwsStateError);
  });

  test('SupabaseConfig accepts non-empty url and anonKey', () {
    expect(
      () => SupabaseConfig.validate('https://xyz.supabase.co', 'anon-key'),
      returnsNormally,
    );
  });
}
