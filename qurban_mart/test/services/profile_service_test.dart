import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_mart/models/profile_model.dart';

void main() {
  test('ProfileModel.fromMap parses nullable fields safely', () {
    final profile = ProfileModel.fromMap({
      'id': 'u-1',
      'full_name': 'Edward Jeremy',
      'email': 'edward@gmail.com',
      'phone': null,
      'avatar_url': null,
    });

    expect(profile.id, 'u-1');
    expect(profile.fullName, 'Edward Jeremy');
    expect(profile.phone, '');
    expect(profile.avatarUrl, isNull);
  });
}
