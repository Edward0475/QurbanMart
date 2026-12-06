import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/profile_model.dart';

class ProfileService {
  final SupabaseClient _client;

  ProfileService({SupabaseClient? client}) : _client = client ?? supabase;

  String get _userId {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw StateError('Pengguna belum masuk.');
    return uid;
  }

  Future<ProfileModel> getMyProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Pengguna belum masuk.');

    final row = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (row == null) {
      return ProfileModel(
        id: user.id,
        fullName: (user.userMetadata?['full_name'] ?? '').toString(),
        email: user.email ?? '',
        phone: '',
      );
    }
    return ProfileModel.fromMap(row);
  }

  Future<ProfileModel> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    final uid = _userId;
    final trimmedEmail = email.trim();
    final currentEmail = _client.auth.currentUser?.email ?? '';

    if (trimmedEmail.isNotEmpty && trimmedEmail != currentEmail) {
      await _client.auth.updateUser(UserAttributes(email: trimmedEmail));
    }

    final payload = {
      'full_name': fullName.trim(),
      'email': trimmedEmail,
      'phone': phone.trim(),
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    final updated = await _client
        .from('profiles')
        .update(payload)
        .eq('id', uid)
        .select()
        .single();

    return ProfileModel.fromMap(updated);
  }

  Future<String> uploadAvatar(Uint8List bytes, String fileExt) async {
    final uid = _userId;
    final ext = fileExt.replaceAll('.', '').toLowerCase();
    final path = '$uid/avatar.$ext';
    await _client.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }
}
