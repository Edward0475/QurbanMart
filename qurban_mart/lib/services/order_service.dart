import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/order_model.dart';

class OrderService {
  final SupabaseClient _client;

  OrderService({SupabaseClient? client}) : _client = client ?? supabase;

  String get _userId {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw StateError('Pengguna belum masuk.');
    return uid;
  }

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static String? normalizeUuidOrNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || !_uuidPattern.hasMatch(trimmed)) {
      return null;
    }
    return trimmed;
  }

  static void validateCheckout({
    required String distributionType,
    String? addressId,
    String? foundationId,
    Map<String, dynamic>? customRecipient,
    required String paymentMethod,
  }) {
    if (paymentMethod.trim().isEmpty) {
      throw ArgumentError('Metode pembayaran wajib dipilih.');
    }
    if (distributionType == 'delivery' &&
        normalizeUuidOrNull(addressId) == null &&
        customRecipient == null) {
      throw ArgumentError('Alamat pengiriman wajib dipilih.');
    }
    if (distributionType == 'sedekah' &&
        normalizeUuidOrNull(foundationId) == null &&
        customRecipient == null) {
      throw ArgumentError('Tujuan penyaluran sedekah wajib dipilih.');
    }
  }

  static String mapRpcError(String rawMessage) {
    if (rawMessage.contains('INSUFFICIENT_BALANCE')) {
      return 'Saldo Qurban tidak mencukupi untuk transaksi ini.';
    }
    if (rawMessage.contains('OUT_OF_STOCK')) {
      return 'Maaf, stok hewan qurban sudah habis.';
    }
    if (rawMessage.contains('ANIMAL_NOT_FOUND')) {
      return 'Data hewan tidak ditemukan.';
    }
    if (rawMessage.contains('UNAUTHENTICATED')) {
      return 'Silakan masuk terlebih dahulu untuk melanjutkan.';
    }
    return 'Gagal memproses pesanan. Silakan coba lagi.';
  }

  Future<List<Map<String, dynamic>>> getFoundations() async {
    final rows = await _client
        .from('foundations')
        .select()
        .eq('is_active', true)
        .order('name');
    return (rows as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<OrderModel> createOrder({
    required String animalId,
    required String distributionType,
    String? addressId,
    String? foundationId,
    Map<String, dynamic>? customFoundationJson,
    required String paymentMethod,
  }) async {
    final safeAddressId = normalizeUuidOrNull(addressId);
    final safeFoundationId = normalizeUuidOrNull(foundationId);

    validateCheckout(
      distributionType: distributionType,
      addressId: safeAddressId,
      foundationId: safeFoundationId,
      customRecipient: customFoundationJson,
      paymentMethod: paymentMethod,
    );

    final orderId = await _client.rpc(
      'create_qurban_order',
      params: {
        'p_animal_id': animalId,
        'p_distribution_type': distributionType,
        'p_address_id': safeAddressId,
        'p_foundation_id': safeFoundationId,
        'p_custom_recipient': customFoundationJson,
        'p_payment_method': paymentMethod,
      },
    );

    return getOrderDetail(orderId.toString());
  }

  Future<List<OrderModel>> getMyOrders() async {
    final uid = _userId;
    final rows = await _client
        .from('orders')
        .select('*, order_tracking_events(*), order_reports(*)')
        .eq('user_id', uid)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => OrderModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<OrderModel> getOrderDetail(String orderId) async {
    final uid = _userId;
    final row = await _client
        .from('orders')
        .select('*, order_tracking_events(*), order_reports(*)')
        .eq('id', orderId)
        .eq('user_id', uid)
        .single();

    return OrderModel.fromMap(row);
  }
}
