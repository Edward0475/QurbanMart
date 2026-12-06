import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:qurban_mart/services/auth_service.dart';

class MockGoTrueClient extends Mock implements GoTrueClient {}

void main() {
  late MockGoTrueClient mockAuth;
  late AuthService authService;

  setUp(() {
    mockAuth = MockGoTrueClient();
    authService = AuthService(authClient: mockAuth);
  });

  test('signIn rejects empty email or password with ArgumentError', () async {
    expect(
      () => authService.signIn(email: '', password: 'secret'),
      throwsArgumentError,
    );
    expect(
      () => authService.signIn(email: 'a@b.com', password: ''),
      throwsArgumentError,
    );
  });

  test('signUp rejects password shorter than 6 characters', () async {
    expect(
      () => authService.signUp(
        fullName: 'Edward',
        email: 'a@b.com',
        password: '123',
      ),
      throwsArgumentError,
    );
  });
}
