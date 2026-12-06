import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';

class AuthService {
  final GoTrueClient _auth;

  AuthService({GoTrueClient? authClient})
      : _auth = authClient ?? supabase.auth;

  User? get currentUser => _auth.currentUser;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      throw ArgumentError('Email dan password wajib diisi.');
    }
    return _auth.signInWithPassword(
      email: trimmedEmail,
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty || trimmedEmail.isEmpty) {
      throw ArgumentError('Nama lengkap dan email wajib diisi.');
    }
    if (password.length < 6) {
      throw ArgumentError('Password minimal 6 karakter.');
    }
    return _auth.signUp(
      email: trimmedEmail,
      password: password,
      data: {'full_name': trimmedName},
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
