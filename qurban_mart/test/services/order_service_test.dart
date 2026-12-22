import 'package:flutter_test/flutter_test.dart';
import 'package:qurban_mart/services/order_service.dart';

void main() {
  test('OrderService.validateCheckout requires paymentMethod and valid target', () {
    expect(
      () => OrderService.validateCheckout(
        distributionType: 'delivery',
        addressId: null,
        foundationId: null,
        paymentMethod: 'Saldo Qurban',
      ),
      throwsArgumentError,
    );
    expect(
      () => OrderService.validateCheckout(
        distributionType: 'delivery',
        addressId: 'addr-1',
        foundationId: null,
        paymentMethod: '',
      ),
      throwsArgumentError,
    );
  });

  test('OrderService.mapRpcError surfaces insufficient balance cleanly', () {
    expect(
      OrderService.mapRpcError('INSUFFICIENT_BALANCE'),
      'Saldo Qurban tidak mencukupi untuk transaksi ini.',
    );
  });

  test('OrderService.normalizeUuidOrNull rejects non-UUID placeholders', () {
    expect(OrderService.normalizeUuidOrNull('default-local'), isNull);
    expect(OrderService.normalizeUuidOrNull('default-yayasan'), isNull);
    expect(OrderService.normalizeUuidOrNull(''), isNull);
    expect(
      OrderService.normalizeUuidOrNull('33333333-3333-3333-3333-333333333301'),
      '33333333-3333-3333-3333-333333333301',
    );
  });

  test('OrderService.validateCheckout allows delivery with customRecipient when addressId is null', () {
    expect(
      () => OrderService.validateCheckout(
        distributionType: 'delivery',
        addressId: null,
        foundationId: null,
        customRecipient: {'name': 'Ahmad', 'address': 'Jl. Melati'},
        paymentMethod: 'Saldo Qurban',
      ),
      returnsNormally,
    );
  });
}
