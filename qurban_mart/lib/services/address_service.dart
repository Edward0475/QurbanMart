import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/address_model.dart';

class AddressService {
  final SupabaseClient _client;

  AddressService({SupabaseClient? client}) : _client = client ?? supabase;

  String get _userId {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw StateError('Pengguna belum masuk.');
    return uid;
  }

  Future<List<AddressModel>> getAddresses() async {
    final uid = _userId;
    final rows = await _client
        .from('user_addresses')
        .select()
        .eq('user_id', uid)
        .order('is_primary', ascending: false)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => AddressModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<AddressModel> addAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String fullAddress,
    bool isPrimary = false,
  }) async {
    final uid = _userId;
    final model = AddressModel(
      id: '',
      userId: uid,
      label: label.trim(),
      recipientName: recipientName.trim(),
      phone: phone.trim(),
      fullAddress: fullAddress.trim(),
      isPrimary: isPrimary,
    );
    final inserted = await _client
        .from('user_addresses')
        .insert(model.toInsertMap())
        .select()
        .single();

    return AddressModel.fromMap(inserted);
  }

  Future<void> updateAddress({
    required String addressId,
    required String label,
    required String recipientName,
    required String phone,
    required String fullAddress,
  }) async {
    final uid = _userId;
    await _client
        .from('user_addresses')
        .update({
          'label': label.trim(),
          'recipient_name': recipientName.trim(),
          'phone': phone.trim(),
          'full_address': fullAddress.trim(),
        })
        .eq('id', addressId)
        .eq('user_id', uid);
  }

  Future<void> setPrimaryAddress(String addressId) async {
    final uid = _userId;
    await _client
        .from('user_addresses')
        .update({'is_primary': true})
        .eq('id', addressId)
        .eq('user_id', uid);
  }

  Future<void> deleteAddress(String addressId) async {
    final uid = _userId;
    await _client
        .from('user_addresses')
        .delete()
        .eq('id', addressId)
        .eq('user_id', uid);
  }
}
