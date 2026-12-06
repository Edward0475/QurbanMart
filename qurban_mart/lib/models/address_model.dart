class AddressModel {
  final String id;
  final String userId;
  final String label;
  final String recipientName;
  final String phone;
  final String fullAddress;
  final bool isPrimary;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.fullAddress,
    required this.isPrimary,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: (map['id'] ?? '').toString(),
      userId: (map['user_id'] ?? '').toString(),
      label: (map['label'] ?? '').toString(),
      recipientName: (map['recipient_name'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      fullAddress: (map['full_address'] ?? '').toString(),
      isPrimary: map['is_primary'] == true,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'user_id': userId,
      'label': label,
      'recipient_name': recipientName,
      'phone': phone,
      'full_address': fullAddress,
      'is_primary': isPrimary,
    };
  }
}
