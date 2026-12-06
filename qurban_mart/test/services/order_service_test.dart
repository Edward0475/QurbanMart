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
}
