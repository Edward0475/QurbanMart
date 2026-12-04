import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_mart/models/address_model.dart';

void main() {
  test('AddressModel.toInsertMap excludes id and maps isPrimary to is_primary', () {
    const addr = AddressModel(
      id: 'temp',
      userId: 'u-1',
      label: 'Rumah',
      recipientName: 'Edward',
      phone: '081234567890',
      fullAddress: 'Jl. Melati No. 12',
      isPrimary: true,
    );

    final map = addr.toInsertMap();
    expect(map.containsKey('id'), isFalse);
    expect(map['is_primary'], isTrue);
    expect(map['recipient_name'], 'Edward');
  });
}
